<?php

return [
    'steadfast' => [
        'base_url' => env('STEADFAST_BASE_URL', env('STEADFAST_API_BASE_URL', 'https://portal.packzy.com/api/v1')),
        'timeout' => env('STEADFAST_TIMEOUT', 15),
        'connect_timeout' => env('STEADFAST_CONNECT_TIMEOUT', 10),
        'retry_times' => env('STEADFAST_RETRY_TIMES', 2),
        'retry_sleep' => env('STEADFAST_RETRY_SLEEP', 200),
    ],
];