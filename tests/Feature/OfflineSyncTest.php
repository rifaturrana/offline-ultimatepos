<?php

namespace Tests\Feature;

use Illuminate\Foundation\Testing\RefreshDatabase;
use Illuminate\Foundation\Testing\WithFaker;
use Illuminate\Support\Facades\DB;
use Tests\TestCase;

class OfflineSyncTest extends TestCase
{
    use RefreshDatabase, WithFaker;

    protected function setUp(): void
    {
        parent::setUp();
        $this->seed(\Database\Seeders\DatabaseSeeder::class);
    }

    public function test_sync_sell_creates_transaction_and_marks_synced()
    {
        $businessId = 1;
        $uuid = 'test-uuid-' . uniqid();

        $payload = [
            'location_id' => 1,
            'products' => [
                [
                    'product_id' => 1,
                    'variation_id' => 1,
                    'quantity' => 1,
                    'unit_price' => 10.00,
                    'unit_price_inc_tax' => 11.00,
                    'line_discount_amount' => 0,
                    'line_discount_type' => 'fixed',
                    'tax_id' => 1,
                    'item_tax' => 1.00,
                    'product_type' => 'single',
                    'enable_stock' => 1,
                ],
            ],
            'payment' => [
                [
                    'amount' => 11.00,
                    'method' => 'cash',
                ],
            ],
        ];

        $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'client_uuid' => $uuid,
                'transaction' => $payload,
            ], [
                'X-Client-UUID' => $uuid,
            ])
            ->assertJsonStructure([
                'success',
                'transaction_id',
                'receipt',
            ]);
    }

    public function test_sync_sell_idempotent_on_duplicate_uuid()
    {
        $businessId = 1;
        $uuid = 'test-idempotent-' . uniqid();

        $payload = [
            'location_id' => 1,
            'products' => [
                [
                    'product_id' => 1,
                    'variation_id' => 1,
                    'quantity' => 1,
                    'unit_price' => 10.00,
                    'unit_price_inc_tax' => 11.00,
                    'line_discount_amount' => 0,
                    'line_discount_type' => 'fixed',
                    'tax_id' => 1,
                    'item_tax' => 1.00,
                    'product_type' => 'single',
                    'enable_stock' => 1,
                ],
            ],
            'payment' => [
                [
                    'amount' => 11.00,
                    'method' => 'cash',
                ],
            ],
        ];

        $response1 = $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'client_uuid' => $uuid,
                'transaction' => $payload,
            ], [
                'X-Client-UUID' => $uuid,
            ]);

        $response2 = $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'client_uuid' => $uuid,
                'transaction' => $payload,
            ], [
                'X-Client-UUID' => $uuid,
            ]);

        $response2->assertJson([
            'success' => true,
            'duplicate' => true,
        ]);
    }

    public function test_sync_sell_returns_422_on_invalid_payload()
    {
        $businessId = 1;
        $uuid = 'test-invalid-' . uniqid();

        $response = $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'client_uuid' => $uuid,
                'transaction' => [],
            ], [
                'X-Client-UUID' => $uuid,
            ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Invalid offline transaction payload',
            ]);
    }

    public function test_sync_sell_returns_422_on_missing_uuid()
    {
        $businessId = 1;

        $response = $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'transaction' => [
                    'location_id' => 1,
                    'products' => [],
                    'payment' => [],
                ],
            ]);

        $response->assertStatus(422)
            ->assertJson([
                'success' => false,
                'message' => 'Client UUID is required',
            ]);
    }

    public function test_sync_sell_marks_conflict_on_stock_error()
    {
        $businessId = 1;
        $uuid = 'test-conflict-' . uniqid();

        $payload = [
            'location_id' => 1,
            'products' => [
                [
                    'product_id' => 999999,
                    'variation_id' => 999999,
                    'quantity' => 999999,
                    'unit_price' => 10.00,
                    'unit_price_inc_tax' => 11.00,
                    'line_discount_amount' => 0,
                    'line_discount_type' => 'fixed',
                    'tax_id' => 1,
                    'item_tax' => 1.00,
                    'product_type' => 'single',
                    'enable_stock' => 1,
                ],
            ],
            'payment' => [
                [
                    'amount' => 11.00,
                    'method' => 'cash',
                ],
            ],
        ];

        $response = $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'client_uuid' => $uuid,
                'transaction' => $payload,
            ], [
                'X-Client-UUID' => $uuid,
            ]);

        $response->assertStatus(409)
            ->assertJson([
                'success' => false,
                'conflict' => true,
            ]);
    }

    public function test_offline_sync_records_table_tracks_status_transitions()
    {
        $businessId = 1;
        $uuid = 'test-status-' . uniqid();

        $payload = [
            'location_id' => 1,
            'products' => [
                [
                    'product_id' => 1,
                    'variation_id' => 1,
                    'quantity' => 1,
                    'unit_price' => 10.00,
                    'unit_price_inc_tax' => 11.00,
                    'line_discount_amount' => 0,
                    'line_discount_type' => 'fixed',
                    'tax_id' => 1,
                    'item_tax' => 1.00,
                    'product_type' => 'single',
                    'enable_stock' => 1,
                ],
            ],
            'payment' => [
                [
                    'amount' => 11.00,
                    'method' => 'cash',
                ],
            ],
        ];

        $this->actingAs($this->getUser($businessId))
            ->postJson('/offline-sync/sell', [
                'client_uuid' => $uuid,
                'transaction' => $payload,
            ], [
                'X-Client-UUID' => $uuid,
            ]);

        $record = DB::table('offline_sync_records')->where('client_uuid', $uuid)->first();

        $this->assertNotNull($record);
        $this->assertEquals('synced', $record->status);
        $this->assertNotNull($record->transaction_id);
        $this->assertEquals($businessId, $record->business_id);
    }

    public function test_snapshot_returns_all_required_collections()
    {
        $businessId = 1;

        $response = $this->actingAs($this->getUser($businessId))
            ->getJson('/offline-sync/snapshot?location_id=1');

        $response->assertStatus(200)
            ->assertJsonStructure([
                'success',
                'server_time',
                'business_id',
                'location_id',
                'business',
                'location',
                'products',
                'customers',
                'tax_rates',
                'payment_types',
                'selling_price_groups',
                'invoice_layouts',
                'invoice_schemes',
            ]);

        $this->assertTrue($response->json('success'));
        $this->assertIsArray($response->json('products'));
        $this->assertIsArray($response->json('customers'));
        $this->assertIsArray($response->json('tax_rates'));
        $this->assertIsArray($response->json('payment_types'));
    }

    public function test_sync_contact_creates_customer_idempotently()
    {
        $this->withoutMiddleware([
            \App\Http\Middleware\Timezone::class,
            \Illuminate\Auth\Middleware\Authenticate::class,
        ]);

        $businessId = 1;
        $uuid = (string) \Illuminate\Support\Str::uuid();
        $contactController = \Mockery::mock(\App\Http\Controllers\ContactController::class);
        $contactController->shouldReceive('store')->once()->andReturn([
            'success' => true,
            'data' => (object) ['id' => 37],
        ]);
        $this->app->instance(\App\Http\Controllers\ContactController::class, $contactController);
        $user = new \App\User(['id' => 1]);

        $first = $this->actingAs($user)
            ->withSession(['user' => ['business_id' => $businessId]])
            ->postJson('/offline-sync/contact', [
                'client_uuid' => $uuid,
                'action' => 'create',
                'contact' => ['type' => 'customer'],
            ]);

        $first->assertOk()->assertJsonStructure(['success', 'contact_id', 'data']);
        $contactId = $first->json('contact_id');

        $second = $this->actingAs($user)
            ->withSession(['user' => ['business_id' => $businessId]])
            ->postJson('/offline-sync/contact', [
                'client_uuid' => $uuid,
                'action' => 'create',
                'contact' => ['type' => 'customer'],
            ]);

        $second->assertOk()->assertJson([
            'success' => true,
            'contact_id' => $contactId,
            'duplicate' => true,
        ]);

        $this->assertSame(1, DB::table('offline_sync_records')->where('client_uuid', $uuid)->count());
    }

    public function test_heartbeat_returns_online_true()
    {
        $businessId = 1;

        $response = $this->actingAs($this->getUser($businessId))
            ->getJson('/offline-sync/heartbeat');

        $response->assertStatus(200)
            ->assertJson([
                'online' => true,
            ])
            ->assertJsonStructure([
                'online',
                'server_time',
            ]);
    }

    public function test_status_returns_business_id_and_time()
    {
        $businessId = 1;

        $response = $this->actingAs($this->getUser($businessId))
            ->getJson('/offline-sync/status');

        $response->assertStatus(200)
            ->assertJsonStructure([
                'business_id',
                'server_time',
            ]);

        $this->assertEquals($businessId, $response->json('business_id'));
    }

    protected function getUser($businessId = 1)
    {
        return \App\Models\User::where('business_id', $businessId)->first()
            ?? \App\Models\User::factory()->create(['business_id' => $businessId]);
    }
}