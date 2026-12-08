<?php
// Contract checks that run inside the image, which has no shell. Started by
// tests/image-test.sh as the image's own user with a read-only root filesystem.

$failed = 0;
function check(string $name, bool $ok, string $detail = ''): void {
    global $failed;
    echo ($ok ? 'PASS ' : 'FAIL ') . $name . ($ok || $detail === '' ? '' : "  [$detail]") . PHP_EOL;
    if (!$ok) { $failed = 1; }
}
function run(array $command): array {
    $p = proc_open($command, [1 => ['pipe', 'w'], 2 => ['redirect', 1]], $pipes);
    $out = stream_get_contents($pipes[1]);
    return [proc_close($p), $out];
}
// The paths for which $bad returns true, which should be none.
function none(array $paths, callable $bad): array {
    $hits = implode(' ', array_filter($paths, $bad));
    return [$hits === '', $hits];
}

$fpm = ['php-fpm', '--fpm-config', '/etc/glpi/php-fpm.conf'];
$me = stat('/proc/self');
check('runs as uid/gid 33', $me['uid'] === 33 && $me['gid'] === 33, "{$me['uid']}:{$me['gid']}");

$want = getenv('EXPECT_VERSION');
$have = implode(' ', array_diff(scandir('version'), ['.', '..']));
check("contains GLPI $want", $have === $want, $have);

$extensions = ['bcmath', 'bz2', 'ctype', 'curl', 'dom', 'exif', 'fileinfo', 'filter', 'gd', 'iconv', 'intl', 'ldap',
    'libxml', 'mbstring', 'mysqli', 'openssl', 'pcntl', 'phar', 'posix', 'session', 'simplexml', 'sodium', 'tokenizer',
    'xmlreader', 'xmlwriter', 'zip', 'zlib', 'Zend OPcache'];
check('has the PHP extensions GLPI requires and recommends', ...none($extensions, fn ($e) => !extension_loaded($e)));
$french = (new IntlDateFormatter('fr_FR', IntlDateFormatter::FULL, IntlDateFormatter::NONE, 'UTC'))->format(0);
check('has the full ICU language data', $french === 'jeudi 1 janvier 1970', (string) $french);

[$code, $out] = run([...$fpm, '-tt']);
check('php-fpm config is valid', $code === 0, $out);
check('php-fpm listens on loopback only, with the ping endpoint',
    str_contains($out, 'listen = 127.0.0.1:9000') && str_contains($out, 'ping.path = /fpm-ping'));

$data = ['/var/glpi/config', '/var/glpi/files', '/var/glpi/logs', '/var/glpi/marketplace'];
array_map('mkdir', $data);
[$code, $out] = run(['php', 'bin/console', 'system:check_requirements']);
check('GLPI console boots and passes its own requirements check', $code === 0, $out);
require 'inc/downstream.php';
check('data paths point at /var/glpi',
    [GLPI_CONFIG_DIR, GLPI_VAR_DIR, GLPI_LOG_DIR, GLPI_MARKETPLACE_DIR] === $data);

// image-test.sh mounts an ini file that sets 77M.
[, $out] = run(['php-fpm', '-i']);
check('ini files in /etc/glpi/php.d override the image (cli + fpm)',
    ini_get('upload_max_filesize') === '77M' && str_contains($out, 'upload_max_filesize => 77M'));

check('application code is root-owned and not writable', ...none(
    ['bin/console', 'src', 'vendor', 'public/index.php', 'inc/downstream.php', 'config', '/usr/libexec/glpi/migrate.php'],
    fn ($p) => fileowner($p) !== 0 || (fileperms($p) & 0022) !== 0));
$public = array_keys(iterator_to_array(new RecursiveIteratorIterator(
    new RecursiveDirectoryIterator('public', FilesystemIterator::SKIP_DOTS))));
check('public/ holds the compiled assets and one PHP file', is_file('public/lib/base.min.js') && is_dir('public/build')
    && array_values(preg_grep('/[.]php$/', $public)) === ['public/index.php']);
check('no source maps', ...none($public, fn ($p) => str_ends_with($p, '.map')));
check('in-tree data directories are removed', ...none(['files', 'marketplace', '.git'], 'file_exists'));

foreach (['migrate.php', 'cron.php'] as $script) {
    [$code, $out] = run(['php', '-l', "/usr/libexec/glpi/$script"]);
    check("$script parses", $code === 0, $out);
}

$tools = fn (array $names) => array_merge(...array_map(fn ($n) => ["/usr/bin/$n", "/bin/$n", "/sbin/$n"], $names));
check('no build tools', ...none($tools(['git', 'composer', 'gcc', 'cc', 'make', 'curl']), 'file_exists'));
if (getenv('VARIANT') === 'dev') {
    check('-dev has a shell and apk', is_executable('/bin/sh') && is_executable('/usr/bin/apk'));
} else {
    check('no shell and no package manager', ...none($tools(['sh', 'ash', 'bash', 'busybox', 'apk']), 'file_exists'));
}

exit($failed);
