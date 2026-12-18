<?php

namespace Tests\Unit;

use App\CourierSetting;
use App\CourierShipment;
use App\Utils\Courier\DTO\ShipmentRequest;
use App\Utils\Courier\Providers\SteadfastProvider;
use Illuminate\Http\Client\ConnectionException;
use Illuminate\Http\Client\Request as ClientRequest;
use Illuminate\Support\Facades\Http;
use Tests\TestCase;

class SteadfastProviderTest extends TestCase
{
    protected function setUp(): void
    {
        parent::setUp();
        config([
            'courier.steadfast.base_url' => 'https://steadfast.test/api/v1',
            'courier.steadfast.retry_sleep' => 0,
        ]);
    }

    public function test_test_connection_uses_the_balance_endpoint_and_credentials(): void
    {
        Http::fake(['*' => Http::response(['status' => 200, 'current_balance' => 500], 200)]);

        $this->assertTrue($this->provider()->testConnection());

        Http::assertSent(function (ClientRequest $request) {
            return str_ends_with($request->url(), '/get_balance')
                && $request->hasHeader('Api-Key', 'test-api-key')
                && $request->hasHeader('Secret-Key', 'test-secret-key')
                && $request->hasHeader('Content-Type', 'application/json')
                && $request->hasHeader('Accept', 'application/json');
        });
    }

    public function test_create_shipment_sends_the_expected_payload_without_retrying(): void
    {
        Http::fake(['*' => Http::response([
            'status' => 200,
            'consignment' => [
                'consignment_id' => 12345,
                'tracking_code' => 'ST-12345',
            ],
        ], 200)]);

        $result = $this->provider()->createShipment(new ShipmentRequest(
            'INV-1001',
            'Customer Name',
            '01700000000',
            'Dhaka, Bangladesh',
            1250,
            'Handle with care'
        ));

        $this->assertSame('12345', $result->consignmentId);
        $this->assertSame('ST-12345', $result->trackingCode);
        Http::assertSentCount(1);
        Http::assertSent(function (ClientRequest $request) {
            return str_ends_with($request->url(), '/create_order')
                && $request['invoice'] === 'INV-1001'
                && $request['cod_amount'] === 1250.0
                && $request['recipient_phone'] === '01700000000';
        });
    }

    public function test_status_lookup_uses_consignment_id_and_normalizes_status(): void
    {
        Http::fake(['*' => Http::response(['status' => 200, 'delivery_status' => 'partial_delivered'], 200)]);
        $shipment = new CourierShipment([
            'consignment_id' => '12345',
            'merchant_order_id' => 'INV-1001',
        ]);

        $status = $this->provider()->getStatus($shipment);

        $this->assertSame('partial_delivered', $status->status);
        $this->assertSame('partial_delivered', $status->rawStatus);
        Http::assertSent(fn (ClientRequest $request) => str_ends_with($request->url(), '/status_by_cid/12345'));
    }

    public function test_test_connection_returns_false_for_an_api_error(): void
    {
        Http::fake(['*' => Http::response(['message' => 'Unauthorized'], 401)]);

        $this->assertFalse($this->provider()->testConnection());
        Http::assertSentCount(1);
    }

    public function test_read_retries_a_server_error_once(): void
    {
        $attempts = 0;
        Http::fake(function () use (&$attempts) {
            $attempts++;

            return $attempts === 1
                ? Http::response(['message' => 'Temporary failure'], 503)
                : Http::response(['status' => 200, 'current_balance' => 25], 200);
        });

        $this->assertTrue($this->provider()->testConnection());
        Http::assertSentCount(2);
    }

    public function test_read_retries_a_connection_failure_once(): void
    {
        $attempts = 0;
        Http::fake(function () use (&$attempts) {
            $attempts++;
            throw new ConnectionException('Connection timed out');
        });

        $this->assertFalse($this->provider()->testConnection());
        $this->assertSame(2, $attempts);
    }

    public function test_create_shipment_does_not_retry_a_connection_failure(): void
    {
        $attempts = 0;
        Http::fake(function () use (&$attempts) {
            $attempts++;
            throw new ConnectionException('Connection timed out');
        });

        try {
            $this->provider()->createShipment(new ShipmentRequest(
                'INV-1002',
                'Customer Name',
                '01700000000',
                'Dhaka, Bangladesh'
            ));
            $this->fail('Expected the connection exception to propagate.');
        } catch (ConnectionException $exception) {
            $this->assertSame(1, $attempts);
        }
    }

    public function test_api_validation_message_is_included_in_the_error(): void
    {
        Http::fake(['*' => Http::response([
            'status' => 422,
            'message' => 'The recipient phone must be 11 digits.',
        ], 422)]);

        try {
            $this->provider()->createShipment(new ShipmentRequest(
                'INV-1003',
                'Customer Name',
                '017',
                'Dhaka, Bangladesh'
            ));
            $this->fail('Expected the courier validation error.');
        } catch (\App\Utils\Courier\Exceptions\CourierException $exception) {
            $this->assertStringContainsString('The recipient phone must be 11 digits.', $exception->getMessage());
        }
    }

    private function provider(): SteadfastProvider
    {
        $setting = new CourierSetting();
        $setting->credentials = [
            'api_key' => 'test-api-key',
            'secret_key' => 'test-secret-key',
        ];

        return new SteadfastProvider($setting);
    }
}