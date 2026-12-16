<?php

namespace Tests\Unit;

use Tests\TestCase;

class SellReturnViewTest extends TestCase
{
    public function test_sell_return_view_does_not_reinitialize_the_validator()
    {
        $viewPath = base_path('resources/views/sell_return/add.blade.php');

        $this->assertFileExists($viewPath);

        $contents = file_get_contents($viewPath);

        $this->assertStringNotContainsString("$('form#sell_return_form').validate();", $contents);
    }
}
