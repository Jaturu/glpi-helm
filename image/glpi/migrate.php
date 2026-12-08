<?php

// Installs GLPI into an empty database or updates an existing one. Run it from
// /var/www/glpi before php-fpm starts. config_db.php is rewritten from GLPI_DB_*
// every time, so the environment stays the single source of the connection.

function console(string ...$arguments): void
{
    $process = proc_open(['php', 'bin/console', ...$arguments], [STDIN, STDOUT, STDERR], $pipes);
    $code = $process === false ? 1 : proc_close($process);
    if ($code !== 0) {
        fwrite(STDERR, "bin/console {$arguments[0]} failed (exit $code)\n");
        exit(1);
    }
}

$env = [];
foreach (['HOST', 'NAME', 'USER', 'PASSWORD'] as $name) {
    $env[$name] = (string) getenv("GLPI_DB_$name");
    if ($env[$name] === '') {
        fwrite(STDERR, "GLPI_DB_$name is not set\n");
        exit(1);
    }
}
$port = getenv('GLPI_DB_PORT') ?: '3306';

mysqli_report(MYSQLI_REPORT_OFF);
$db = mysqli_init();
if (!@$db->real_connect($env['HOST'], $env['USER'], $env['PASSWORD'], $env['NAME'], (int) $port)) {
    fwrite(STDERR, "database {$env['HOST']}:$port/{$env['NAME']}: {$db->connect_error}\n");
    exit(1);
}
$result = $db->query("SELECT COUNT(*) FROM information_schema.tables
    WHERE table_schema = DATABASE() AND table_type = 'BASE TABLE' AND LEFT(table_name, 5) = 'glpi_'");
if ($result === false) {
    fwrite(STDERR, "could not list the tables: {$db->error}\n");
    exit(1);
}
$tables = (int) $result->fetch_row()[0];
$db->close();

$connection = [
    '--no-interaction', '--reconfigure',
    "--db-host={$env['HOST']}", "--db-port=$port", "--db-name={$env['NAME']}",
    "--db-user={$env['USER']}", "--db-password={$env['PASSWORD']}",
];
if ($tables === 0) {
    echo "empty database: installing GLPI\n";
    $language = getenv('GLPI_DEFAULT_LANGUAGE') ?: 'en_GB';
    console('database:install', ...$connection, ...["--default-language=$language", '--no-telemetry']);
} else {
    echo "existing database ($tables GLPI tables): updating\n";
    console('database:configure', ...$connection);
    console('database:update', '--no-interaction', '--no-telemetry');
}

$url = (string) getenv('GLPI_URL');
if ($url !== '') {
    console('config:set', 'url_base', $url);
}
