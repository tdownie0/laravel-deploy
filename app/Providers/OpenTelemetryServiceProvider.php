<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use OpenTelemetry\API\Globals;
use OpenTelemetry\API\Trace\TracerInterface;
use OpenTelemetry\Contrib\Otlp\OtlpHttpTransportFactory;
use OpenTelemetry\Contrib\Otlp\SpanExporter;
use OpenTelemetry\SDK\Common\Attribute\Attributes;
use OpenTelemetry\SDK\Resource\ResourceInfo;
use OpenTelemetry\SDK\Resource\ResourceInfoFactory;
use OpenTelemetry\SDK\Sdk;
use OpenTelemetry\SDK\Trace\SpanProcessor\SimpleSpanProcessor;
use OpenTelemetry\SDK\Trace\TracerProvider;

class OpenTelemetryServiceProvider extends ServiceProvider
{
    public function register(): void
    {
        $this->app->singleton(TracerInterface::class, function ($app) {
            $resource = ResourceInfoFactory::emptyResource()->merge(
                ResourceInfo::create(Attributes::create([
                    'service.name' => config('opentelemetry.service_name'),
                    'service.version' => config('opentelemetry.service_version'),
                    'deployment.environment' => config('opentelemetry.deployment_environment'),
                ]))
            );

            $transport = (new OtlpHttpTransportFactory())->create(
                config('opentelemetry.exporter.otlp_endpoint') . '/v1/traces',
                'application/x-protobuf'
            );

            $spanExporter = new SpanExporter($transport);

            $tracerProvider = TracerProvider::builder()
                ->addSpanProcessor(new SimpleSpanProcessor($spanExporter))
                ->setResource($resource)
                ->build();

            Globals::registerInitializer(fn (Sdk $sdk) => $sdk->setTracerProvider($tracerProvider));

            return $tracerProvider->getTracer('laravel-instrumentation');
        });
    }

    public function boot(): void
    {
        //
    }
}