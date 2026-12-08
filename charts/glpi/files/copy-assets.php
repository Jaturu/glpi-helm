<?php
// Prepare the pod's volumes. The chart runs this with `php -r`, because the
// image has no shell. public/ is copied from the image for nginx, and the data
// directories are created on the volume. Existing data is left alone.

set_error_handler(function (int $level, string $message): never {
    fwrite(STDERR, "copy-assets: {$message}\n");
    exit(1);
});

$items = new RecursiveIteratorIterator(
    new RecursiveDirectoryIterator('/var/www/glpi/public', FilesystemIterator::SKIP_DOTS),
    RecursiveIteratorIterator::SELF_FIRST
);
$copied = 0;
foreach ($items as $item) {
    $target = '/public/' . $items->getSubPathname();
    if ($item->isDir()) {
        is_dir($target) || mkdir($target, 0755, true);
    } else {
        copy($item->getPathname(), $target);
        $copied++;
    }
}
fwrite(STDOUT, "public/: {$copied} files copied\n");

foreach (['config', 'files', 'logs', 'marketplace'] as $name) {
    is_dir("/var/glpi/{$name}") || mkdir("/var/glpi/{$name}", 0755, true);
}
