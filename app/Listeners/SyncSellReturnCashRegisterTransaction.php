<?php

namespace App\Listeners;

use App\Events\TransactionPaymentAdded;
use App\Events\TransactionPaymentDeleted;
use App\Events\TransactionPaymentUpdated;
use App\Transaction;
use App\Utils\CashRegisterUtil;

class SyncSellReturnCashRegisterTransaction
{
    protected $cashRegisterUtil;

    public function __construct(CashRegisterUtil $cashRegisterUtil)
    {
        $this->cashRegisterUtil = $cashRegisterUtil;
    }

    /**
     * Sync cash register refunds for sell-return payment events.
     *
     * @param  mixed  $event
     * @return void
     */
    public function handle($event)
    {
        $payment = $event->transactionPayment;
        $transaction_type = null;

        if ($event instanceof TransactionPaymentAdded) {
            $transaction_type = $event->formInput['transaction_type'] ?? null;
        } elseif ($event instanceof TransactionPaymentUpdated) {
            $transaction_type = $event->transactionType;
        }

        if (empty($transaction_type) && ! empty($payment->transaction_id)) {
            $transaction_type = Transaction::where('id', $payment->transaction_id)->value('type');
        }

        if ($transaction_type != 'sell_return') {
            return;
        }

        if ($event instanceof TransactionPaymentAdded) {
            $this->cashRegisterUtil->addSellReturnPayment($payment);
        } elseif ($event instanceof TransactionPaymentUpdated) {
            $this->cashRegisterUtil->updateSellReturnPayment($payment);
        } elseif ($event instanceof TransactionPaymentDeleted) {
            $this->cashRegisterUtil->deleteSellReturnPayment($payment);
        }
    }
}
