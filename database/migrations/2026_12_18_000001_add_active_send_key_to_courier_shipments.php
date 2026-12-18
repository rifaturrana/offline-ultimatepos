<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    public function up()
    {
        Schema::table('courier_shipments', function (Blueprint $table) {
            $table->string('active_send_key', 100)->nullable()->unique();
        });
    }

    public function down()
    {
        Schema::table('courier_shipments', function (Blueprint $table) {
            $table->dropUnique(['active_send_key']);
            $table->dropColumn('active_send_key');
        });
    }
};