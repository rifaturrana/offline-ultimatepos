<?php

namespace App\Utils\Courier\Exceptions;

use RuntimeException;

class CourierException extends RuntimeException
{
	public function __construct(string $message, public ?int $httpStatus = null)
	{
		parent::__construct($message);
	}
}