<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;
use Spatie\Permission\Models\Permission;

return new class extends Migration
{
    public function up()
    {
        Schema::create('courier_settings', function (Blueprint $table) {
            $table->increments('id');
            $table->unsignedInteger('business_id');
            $table->foreign('business_id')->references('id')->on('business')->onDelete('cascade');
            $table->string('provider', 32);
            $table->boolean('is_active')->default(false);
            $table->text('credentials')->nullable();
            $table->json('config')->nullable();
            $table->text('token_data')->nullable();
            $table->timestamp('last_tested_at')->nullable();
            $table->timestamps();
            $table->unique(['business_id', 'provider']);
        });

        Schema::create('courier_shipments', function (Blueprint $table) {
            $table->increments('id');
            $table->unsignedInteger('business_id');
            $table->foreign('business_id')->references('id')->on('business')->onDelete('cascade');
            $table->unsignedInteger('transaction_id');
            $table->foreign('transaction_id')->references('id')->on('transactions')->onDelete('cascade');
            $table->string('provider', 32);
            $table->string('merchant_order_id', 191);
            $table->string('consignment_id')->nullable();
            $table->string('tracking_code')->nullable();
            $table->string('status', 32)->default('pending');
            $table->string('raw_status')->nullable();
            $table->decimal('cod_amount', 22, 4)->default(0);
            $table->decimal('delivery_charge', 22, 4)->default(0);
            $table->string('recipient_name');
            $table->string('recipient_phone', 32);
            $table->text('recipient_address');
            $table->json('location')->nullable();
            $table->json('request_payload')->nullable();
            $table->json('response_payload')->nullable();
            $table->text('error_message')->nullable();
            $table->unsignedInteger('created_by')->nullable();
            $table->foreign('created_by')->references('id')->on('users')->onDelete('set null');
            $table->timestamps();
            $table->index(['transaction_id', 'provider', 'status'], 'courier_shipments_transaction_provider_status_idx');
            $table->index(['business_id', 'status']);
        });

        Schema::create('courier_shipment_events', function (Blueprint $table) {
            $table->increments('id');
            $table->unsignedInteger('business_id');
            $table->foreign('business_id')->references('id')->on('business')->onDelete('cascade');
            $table->unsignedInteger('shipment_id');
            $table->foreign('shipment_id')->references('id')->on('courier_shipments')->onDelete('cascade');
            $table->string('status', 32);
            $table->string('raw_status')->nullable();
            $table->json('payload')->nullable();
            $table->string('source', 20);
            $table->timestamp('created_at')->useCurrent();
            $table->index(['shipment_id', 'created_at']);
        });

        foreach (['courier.settings', 'courier.send', 'courier.view'] as $permission) {
            Permission::firstOrCreate([
                'name' => $permission,
                'guard_name' => 'web',
            ]);
        }
    }

    public function down()
    {
        Schema::dropIfExists('courier_shipment_events');
        Schema::dropIfExists('courier_shipments');
        Schema::dropIfExists('courier_settings');
    }
};