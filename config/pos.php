<?php

return [
    'offline_mode' => [
        'enabled' => env('POS_OFFLINE_ENABLED', true),
        'max_offline_days' => env('POS_MAX_OFFLINE_DAYS', 7),
        'allow_overselling' => env('POS_OFFLINE_OVERSELLING', true),
        'auto_sync' => env('POS_AUTO_SYNC', true),
        'receipt_print' => env('POS_OFFLINE_RECEIPT_PRINT', true),
    ],
    'sync' => [
        'batch_size' => 10,
        'max_retries' => 5,
        'retry_delays' => [30, 120, 300, 900, 3600],
        'heartbeat_interval' => 30,
    ],
];
