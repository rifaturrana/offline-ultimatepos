<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

class CreateOfflineSyncRecordsTable extends Migration
{
    public function up()
    {
        Schema::create('offline_sync_records', function (Blueprint $table) {
            $table->id();
            $table->uuid('client_uuid')->unique();
            $table->unsignedInteger('business_id')->nullable();
            $table->unsignedInteger('location_id')->nullable();
            $table->unsignedBigInteger('transaction_id')->nullable();
            $table->string('status', 20)->default('syncing');
            $table->longText('payload')->nullable();
            $table->longText('response')->nullable();
            $table->timestamps();

            $table->index(['business_id', 'status']);
        });
    }

    public function down()
    {
        Schema::dropIfExists('offline_sync_records');
    }
}
