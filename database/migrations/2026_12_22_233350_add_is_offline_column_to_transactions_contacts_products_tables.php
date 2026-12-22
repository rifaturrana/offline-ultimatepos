<?php

use Illuminate\Database\Migrations\Migration;
use Illuminate\Database\Schema\Blueprint;
use Illuminate\Support\Facades\Schema;

return new class extends Migration
{
    /**
     * Run the migrations.
     *
     * @return void
     */
    public function up()
    {
        // Add is_offline to transactions table
        Schema::table('transactions', function (Blueprint $table) {
            $table->boolean('is_offline')->default(false)->after('status');
        });

        // Add is_offline to contacts table
        Schema::table('contacts', function (Blueprint $table) {
            $table->boolean('is_offline')->default(false)->after('type');
        });

        // Add is_offline to products table
        Schema::table('products', function (Blueprint $table) {
            $table->boolean('is_offline')->default(false)->after('type');
        });
    }

    /**
     * Reverse the migrations.
     *
     * @return void
     */
    public function down()
    {
        Schema::table('transactions', function (Blueprint $table) {
            $table->dropColumn('is_offline');
        });

        Schema::table('contacts', function (Blueprint $table) {
            $table->dropColumn('is_offline');
        });

        Schema::table('products', function (Blueprint $table) {
            $table->dropColumn('is_offline');
        });
    }
};