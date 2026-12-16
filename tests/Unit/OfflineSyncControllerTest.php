<?php

namespace Tests\Unit;

use App\Http\Controllers\OfflineSyncController;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class OfflineSyncControllerTest extends TestCase
{
    protected OfflineSyncController $controller;

    protected function setUp(): void
    {
        parent::setUp();
        $this->controller = new OfflineSyncController();
        $this->seed(\Database\Seeders\DatabaseSeeder::class);
    }

    public function test_heartbeat_returns_online_true()
    {
        $request = Request::create('/offline-sync/heartbeat', 'GET');
        $request->setLaravelSession($this->app['session']);
        $request->setUserResolver(fn() => $this->getUser());

        $response = $this->controller->heartbeat();

        $this->assertEquals(200, $response->getStatusCode());
        $data = $response->getData(true);
        $this->assertTrue($data['online']);
        $this->assertArrayHasKey('server_time', $data);
    }

    public function test_status_returns_business_id_and_time()
    {
        $user = $this->getUser();
        $request = Request::create('/offline-sync/status', 'GET');
        $request->setLaravelSession($this->app['session']);
        $request->setUserResolver(fn() => $user);

        $response = $this->controller->status();

        $this->assertEquals(200, $response->getStatusCode());
        $data = $response->getData(true);
        $this->assertEquals($user->business_id, $data['business_id']);
        $this->assertArrayHasKey('server_time', $data);
    }

    public function test_snapshot_returns_all_required_collections()
    {
        $user = $this->getUser();
        $request = Request::create('/offline-sync/snapshot?location_id=1', 'GET');
        $request->setLaravelSession($this->app['session']);
        $request->setUserResolver(fn() => $user);

        $response = $this->controller->snapshot($request);

        $this->assertEquals(200, $response->getStatusCode());
        $data = $response->getData(true);
        $this->assertTrue($data['success']);
        $this->assertArrayHasKey('server_time', $data);
        $this->assertArrayHasKey('business_id', $data);
        $this->assertArrayHasKey('location_id', $data);
        $this->assertArrayHasKey('business', $data);
        $this->assertArrayHasKey('location', $data);
        $this->assertArrayHasKey('products', $data);
        $this->assertArrayHasKey('customers', $data);
        $this->assertArrayHasKey('tax_rates', $data);
        $this->assertArrayHasKey('payment_types', $data);
        $this->assertArrayHasKey('selling_price_groups', $data);
        $this->assertArrayHasKey('invoice_layouts', $data);
        $this->assertArrayHasKey('invoice_schemes', $data);

        $this->assertIsArray($data['products']);
        $this->assertIsArray($data['customers']);
        $this->assertIsArray($data['tax_rates']);
        $this->assertIsArray($data['payment_types']);
        $this->assertIsArray($data['selling_price_groups']);
        $this->assertIsArray($data['invoice_layouts']);
        $this->assertIsArray($data['invoice_schemes']);
    }

    public function test_snapshot_products_have_required_fields()
    {
        $user = $this->getUser();
        $request = Request::create('/offline-sync/snapshot?location_id=1', 'GET');
        $request->setLaravelSession($this->app['session']);
        $request->setUserResolver(fn() => $user);

        $response = $this->controller->snapshot($request);
        $data = $response->getData(true);

        if (count($data['products']) > 0) {
            $product = $data['products'][0];
            $this->assertArrayHasKey('product_id', $product);
            $this->assertArrayHasKey('variation_id', $product);
            $this->assertArrayHasKey('name', $product);
            $this->assertArrayHasKey('type', $product);
            $this->assertArrayHasKey('enable_stock', $product);
            $this->assertArrayHasKey('sku', $product);
            $this->assertArrayHasKey('sub_sku', $product);
            $this->assertArrayHasKey('sell_price_inc_tax', $product);
            $this->assertArrayHasKey('sell_price_exc_tax', $product);
            $this->assertArrayHasKey('tax_id', $product);
            $this->assertArrayHasKey('tax_percent', $product);
            $this->assertArrayHasKey('has_modifiers', $product);
            $this->assertArrayHasKey('qty_available', $product);
        }
    }

    public function test_snapshot_customers_have_required_fields()
    {
        $user = $this->getUser();
        $request = Request::create('/offline-sync/snapshot?location_id=1', 'GET');
        $request->setLaravelSession($this->app['session']);
        $request->setUserResolver(fn() => $user);

        $response = $this->controller->snapshot($request);
        $data = $response->getData(true);

        if (count($data['customers']) > 0) {
            $customer = $data['customers'][0];
            $this->assertArrayHasKey('id', $customer);
            $this->assertArrayHasKey('name', $customer);
            $this->assertArrayHasKey('mobile', $customer);
            $this->assertArrayHasKey('email', $customer);
            $this->assertArrayHasKey('customer_group_id', $customer);
            $this->assertArrayHasKey('discount_percent', $customer);
            $this->assertArrayHasKey('price_calculation_type', $customer);
            $this->assertArrayHasKey('selling_price_group_id', $customer);
        }
    }

    protected function getUser()
    {
        return \App\Models\User::where('business_id', 1)->first()
            ?? \App\Models\User::factory()->create(['business_id' => 1]);
    }
}