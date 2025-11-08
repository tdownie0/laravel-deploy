<?php

return [
    'service_name' => env('OTEL_SERVICE_NAME', 'laravel-php'),
    'service_version' => env('OTEL_SERVICE_VERSION', '1.0.0'),
    'deployment_environment' => env('APP_ENV', 'production'),
    
    'exporter' => [
        'otlp_endpoint' => env('OTEL_EXPORTER_OTLP_ENDPOINT', 'http://alloy.monitoring.svc.cluster.local:4318'),
        'protocol' => env('OTEL_EXPORTER_OTLP_PROTOCOL', 'http/protobuf'),
    ],
    
    'traces' => [
        'enabled' => env('OTEL_TRACES_ENABLED', true),
        'sample_rate' => env('OTEL_TRACES_SAMPLE_RATE', 1.0),
    ],
    
    'metrics' => [
        'enabled' => env('OTEL_METRICS_ENABLED', true),
    ],
    
    'logs' => [
        'enabled' => env('OTEL_LOGS_ENABLED', true),
    ],
];