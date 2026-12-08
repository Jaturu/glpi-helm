<?php

// Runs GLPI's automatic actions every CRON_INTERVAL seconds, 60 by default. Run
// it from /var/www/glpi. SIGTERM ends the wait at once, or the loop after the
// current run.

pcntl_async_signals(true);
foreach ([SIGTERM, SIGINT] as $signal) {
    pcntl_signal($signal, function (): never {
        exit(0);
    });
}

$interval = max(1, (int) (getenv('CRON_INTERVAL') ?: 60));
while (true) {
    $process = proc_open(['php', 'front/cron.php'], [STDIN, STDOUT, STDERR], $pipes);
    $code = $process === false ? 1 : proc_close($process);
    if ($code !== 0) {
        fwrite(STDERR, "cron run failed (exit $code)\n");
    }
    sleep($interval);
}
