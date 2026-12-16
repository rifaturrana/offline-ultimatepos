-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: localhost
-- Generation Time: Dec 15, 2026 at 06:48 PM
-- Server version: 10.4.28-MariaDB
-- PHP Version: 8.2.4

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `ultimate_pos`
--

-- --------------------------------------------------------

--
-- Table structure for table `accounts`
--

CREATE TABLE `accounts` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(11) NOT NULL,
  `name` varchar(191) NOT NULL,
  `account_number` varchar(191) NOT NULL,
  `account_details` text DEFAULT NULL,
  `account_type_id` int(11) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `created_by` int(11) NOT NULL,
  `is_closed` tinyint(1) NOT NULL DEFAULT 0,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `accounts`
--

INSERT INTO `accounts` (`id`, `business_id`, `name`, `account_number`, `account_details`, `account_type_id`, `note`, `created_by`, `is_closed`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'Cash', '0', '[{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null}]', 0, NULL, 1, 0, NULL, '2026-10-30 10:47:02', '2026-10-30 10:47:02'),
(2, 1, 'Bank', '0', '[{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null}]', 0, NULL, 1, 0, NULL, '2026-10-30 10:47:10', '2026-10-30 10:47:10'),
(3, 1, 'Bikash', '0', '[{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null}]', 0, NULL, 1, 0, NULL, '2026-10-30 10:47:44', '2026-10-30 10:47:44'),
(4, 1, 'Nagad', '0', '[{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null}]', 0, NULL, 1, 0, NULL, '2026-10-30 10:47:55', '2026-10-30 10:47:55'),
(5, 1, 'Rocket', '0', '[{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null},{\"label\":null,\"value\":null}]', 0, NULL, 1, 0, NULL, '2026-10-30 10:48:04', '2026-10-30 10:48:04');

-- --------------------------------------------------------

--
-- Table structure for table `account_transactions`
--

CREATE TABLE `account_transactions` (
  `id` int(10) UNSIGNED NOT NULL,
  `account_id` int(11) NOT NULL,
  `type` enum('debit','credit') NOT NULL,
  `sub_type` enum('opening_balance','fund_transfer','deposit') DEFAULT NULL,
  `amount` decimal(22,4) NOT NULL,
  `reff_no` varchar(191) DEFAULT NULL,
  `operation_date` datetime NOT NULL,
  `created_by` int(11) NOT NULL,
  `transaction_id` int(11) DEFAULT NULL,
  `transaction_payment_id` int(11) DEFAULT NULL,
  `transfer_transaction_id` int(11) DEFAULT NULL,
  `note` text DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `account_transactions`
--

INSERT INTO `account_transactions` (`id`, `account_id`, `type`, `sub_type`, `amount`, `reff_no`, `operation_date`, `created_by`, `transaction_id`, `transaction_payment_id`, `transfer_transaction_id`, `note`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'credit', NULL, 500.0000, NULL, '2026-11-01 12:37:39', 1, 78, 2, NULL, NULL, NULL, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(2, 1, 'credit', NULL, 3200.0000, NULL, '2026-12-15 21:15:35', 2, 90, 4, NULL, NULL, NULL, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `account_types`
--

CREATE TABLE `account_types` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `parent_account_type_id` int(11) DEFAULT NULL,
  `business_id` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `activity_log`
--

CREATE TABLE `activity_log` (
  `id` int(10) UNSIGNED NOT NULL,
  `log_name` varchar(191) DEFAULT NULL,
  `description` text NOT NULL,
  `subject_id` int(11) DEFAULT NULL,
  `subject_type` varchar(191) DEFAULT NULL,
  `event` varchar(191) DEFAULT NULL,
  `business_id` int(11) DEFAULT NULL,
  `causer_id` int(11) DEFAULT NULL,
  `causer_type` varchar(191) DEFAULT NULL,
  `properties` text DEFAULT NULL,
  `batch_uuid` char(36) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `activity_log`
--

INSERT INTO `activity_log` (`id`, `log_name`, `description`, `subject_id`, `subject_type`, `event`, `business_id`, `causer_id`, `causer_type`, `properties`, `batch_uuid`, `created_at`, `updated_at`) VALUES
(1, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:52:25', '2026-10-29 19:52:25'),
(2, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:53:10', '2026-10-29 19:53:10'),
(3, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:54:46', '2026-10-29 19:54:46'),
(4, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:55:48', '2026-10-29 19:55:48'),
(5, 'default', 'added', 2, 'App\\User', NULL, 1, 1, 'App\\User', '{\"name\":\" Md. Tanvir Ahmed Shaikat\"}', NULL, '2026-10-29 19:57:43', '2026-10-29 19:57:43'),
(6, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:58:38', '2026-10-29 19:58:38'),
(7, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-10-29 19:58:42', '2026-10-29 19:58:42'),
(8, 'default', 'logout', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-10-29 19:58:53', '2026-10-29 19:58:53'),
(9, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:58:59', '2026-10-29 19:58:59'),
(10, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:59:31', '2026-10-29 19:59:31'),
(11, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-29 19:59:34', '2026-10-29 19:59:34'),
(12, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 08:34:44', '2026-10-30 08:34:44'),
(13, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 08:55:11', '2026-10-30 08:55:11'),
(14, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 10:52:41', '2026-10-30 10:52:41'),
(15, 'default', 'added', 2, 'App\\Contact', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 13:04:17', '2026-10-30 13:04:17'),
(16, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 13:54:03', '2026-10-30 13:54:03'),
(17, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 13:54:14', '2026-10-30 13:54:14'),
(18, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-30 13:54:20', '2026-10-30 13:54:20'),
(19, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-31 02:36:13', '2026-10-31 02:36:13'),
(20, 'default', 'added', 38, 'App\\Transaction', NULL, 1, 1, 'App\\User', '{\"attributes\":{\"type\":\"sell\",\"status\":\"draft\",\"sub_status\":\"quotation\",\"final_total\":2750}}', NULL, '2026-10-31 05:59:59', '2026-10-31 05:59:59'),
(21, 'default', 'added', 3, 'App\\Contact', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-31 06:01:39', '2026-10-31 06:01:39'),
(22, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-31 07:03:18', '2026-10-31 07:03:18'),
(23, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-10-31 10:42:35', '2026-10-31 10:42:35'),
(24, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-10-31 12:56:28', '2026-10-31 12:56:28'),
(25, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-10-31 19:02:29', '2026-10-31 19:02:29'),
(26, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-01 02:23:14', '2026-11-01 02:23:14'),
(27, 'default', 'added', 73, 'App\\Transaction', NULL, 1, 1, 'App\\User', '{\"attributes\":{\"payment_status\":\"due\"}}', NULL, '2026-11-01 04:07:56', '2026-11-01 04:07:56'),
(28, 'default', 'added', 78, 'App\\Transaction', NULL, 1, 1, 'App\\User', '{\"attributes\":{\"type\":\"sell\",\"status\":\"final\",\"payment_status\":\"paid\",\"final_total\":100}}', NULL, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(29, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-01 10:42:55', '2026-11-01 10:42:55'),
(30, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-02 02:58:20', '2026-11-02 02:58:20'),
(31, 'default', 'added', 4, 'App\\Contact', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-02 03:14:01', '2026-11-02 03:14:01'),
(32, 'default', 'added', 86, 'App\\Transaction', NULL, 1, 1, 'App\\User', '{\"attributes\":{\"type\":\"sell\",\"status\":\"final\",\"payment_status\":\"due\",\"final_total\":12629}}', NULL, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(33, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-02 07:31:29', '2026-11-02 07:31:29'),
(34, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-02 07:58:18', '2026-11-02 07:58:18'),
(35, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-02 12:26:25', '2026-11-02 12:26:25'),
(36, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-11-05 19:06:40', '2026-11-05 19:06:40'),
(37, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-06 03:00:32', '2026-11-06 03:00:32'),
(38, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-11-06 16:24:25', '2026-11-06 16:24:25'),
(39, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-10 13:11:09', '2026-11-10 13:11:09'),
(40, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-24 06:13:02', '2026-11-24 06:13:02'),
(41, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-24 06:14:20', '2026-11-24 06:14:20'),
(42, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-11-24 06:14:31', '2026-11-24 06:14:31'),
(43, 'default', 'login', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-24 06:17:24', '2026-11-24 06:17:24'),
(44, 'default', 'logout', 1, 'App\\User', NULL, 1, 1, 'App\\User', '[]', NULL, '2026-11-24 06:32:17', '2026-11-24 06:32:17'),
(45, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-12-02 18:25:43', '2026-12-02 18:25:43'),
(46, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-12-08 19:18:51', '2026-12-08 19:18:51'),
(47, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-12-15 15:00:21', '2026-12-15 15:00:21'),
(48, 'default', 'login', 2, 'App\\User', NULL, 1, 2, 'App\\User', '[]', NULL, '2026-12-15 15:03:57', '2026-12-15 15:03:57'),
(49, 'default', 'added', 90, 'App\\Transaction', NULL, 1, 2, 'App\\User', '{\"attributes\":{\"type\":\"sell\",\"status\":\"final\",\"payment_status\":\"paid\",\"final_total\":3200}}', NULL, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `barcodes`
--

CREATE TABLE `barcodes` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `width` double(22,4) DEFAULT NULL,
  `height` double(22,4) DEFAULT NULL,
  `paper_width` double(22,4) DEFAULT NULL,
  `paper_height` double(22,4) DEFAULT NULL,
  `top_margin` double(22,4) DEFAULT NULL,
  `left_margin` double(22,4) DEFAULT NULL,
  `row_distance` double(22,4) DEFAULT NULL,
  `col_distance` double(22,4) DEFAULT NULL,
  `stickers_in_one_row` int(11) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_continuous` tinyint(1) NOT NULL DEFAULT 0,
  `stickers_in_one_sheet` int(11) DEFAULT NULL,
  `business_id` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `barcodes`
--

INSERT INTO `barcodes` (`id`, `name`, `description`, `width`, `height`, `paper_width`, `paper_height`, `top_margin`, `left_margin`, `row_distance`, `col_distance`, `stickers_in_one_row`, `is_default`, `is_continuous`, `stickers_in_one_sheet`, `business_id`, `created_at`, `updated_at`) VALUES
(1, '20 Labels per Sheet', 'Sheet Size: 8.5\" x 11\", Label Size: 4\" x 1\", Labels per sheet: 20', 4.0000, 1.0000, 8.5000, 11.0000, 0.5000, 0.1250, 0.0000, 0.1875, 2, 0, 0, 20, NULL, '2017-12-18 00:13:44', '2017-12-18 00:13:44'),
(2, '30 Labels per sheet', 'Sheet Size: 8.5\" x 11\", Label Size: 2.625\" x 1\", Labels per sheet: 30', 2.6250, 1.0000, 8.5000, 11.0000, 0.5000, 0.1880, 0.0000, 0.1250, 3, 0, 0, 30, NULL, '2017-12-18 00:04:39', '2017-12-18 00:10:40'),
(3, '32 Labels per sheet', 'Sheet Size: 8.5\" x 11\", Label Size: 2\" x 1.25\", Labels per sheet: 32', 2.0000, 1.2500, 8.5000, 11.0000, 0.5000, 0.2500, 0.0000, 0.0000, 4, 0, 0, 32, NULL, '2017-12-17 23:55:40', '2017-12-17 23:55:40'),
(4, '40 Labels per sheet', 'Sheet Size: 8.5\" x 11\", Label Size: 2\" x 1\", Labels per sheet: 40', 2.0000, 1.0000, 8.5000, 11.0000, 0.5000, 0.2500, 0.0000, 0.0000, 4, 0, 0, 40, NULL, '2017-12-17 23:58:40', '2017-12-17 23:58:40'),
(5, '50 Labels per Sheet', 'Sheet Size: 8.5\" x 11\", Label Size: 1.5\" x 1\", Labels per sheet: 50', 1.5000, 1.0000, 8.5000, 11.0000, 0.5000, 0.5000, 0.0000, 0.0000, 5, 0, 0, 50, NULL, '2017-12-17 23:51:10', '2017-12-17 23:51:10'),
(6, 'Continuous Rolls - 31.75mm x 25.4mm', 'Label Size: 31.75mm x 25.4mm, Gap: 3.18mm', 1.2500, 1.0000, 1.2500, 0.0000, 0.1250, 0.0000, 0.1250, 0.0000, 1, 0, 1, NULL, NULL, '2017-12-17 23:51:10', '2017-12-17 23:51:10');

-- --------------------------------------------------------

--
-- Table structure for table `bookings`
--

CREATE TABLE `bookings` (
  `id` int(10) UNSIGNED NOT NULL,
  `contact_id` int(10) UNSIGNED NOT NULL,
  `waiter_id` int(10) UNSIGNED DEFAULT NULL,
  `table_id` int(10) UNSIGNED DEFAULT NULL,
  `correspondent_id` int(11) DEFAULT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `location_id` int(10) UNSIGNED NOT NULL,
  `booking_start` datetime NOT NULL,
  `booking_end` datetime NOT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `booking_status` varchar(191) NOT NULL,
  `booking_note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `brands`
--

CREATE TABLE `brands` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `brands`
--

INSERT INTO `brands` (`id`, `business_id`, `name`, `description`, `created_by`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'RFL', 'RFL', 1, NULL, '2026-10-30 11:49:59', '2026-10-30 11:49:59'),
(2, 1, 'RFL', 'Rainbow Paints', 1, NULL, '2026-10-31 11:09:54', '2026-10-31 11:09:54');

-- --------------------------------------------------------

--
-- Table structure for table `business`
--

CREATE TABLE `business` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `currency_id` int(10) UNSIGNED NOT NULL,
  `start_date` date DEFAULT NULL,
  `tax_number_1` varchar(100) DEFAULT NULL,
  `tax_label_1` varchar(10) DEFAULT NULL,
  `tax_number_2` varchar(100) DEFAULT NULL,
  `tax_label_2` varchar(10) DEFAULT NULL,
  `code_label_1` varchar(191) DEFAULT NULL,
  `code_1` varchar(191) DEFAULT NULL,
  `code_label_2` varchar(191) DEFAULT NULL,
  `code_2` varchar(191) DEFAULT NULL,
  `default_sales_tax` int(10) UNSIGNED DEFAULT NULL,
  `default_profit_percent` double(5,2) NOT NULL DEFAULT 0.00,
  `owner_id` int(10) UNSIGNED NOT NULL,
  `time_zone` varchar(191) NOT NULL DEFAULT 'Asia/Kolkata',
  `fy_start_month` tinyint(4) NOT NULL DEFAULT 1,
  `accounting_method` enum('fifo','lifo','avco') NOT NULL DEFAULT 'fifo',
  `default_sales_discount` decimal(5,2) DEFAULT NULL,
  `sell_price_tax` enum('includes','excludes') NOT NULL DEFAULT 'includes',
  `logo` varchar(191) DEFAULT NULL,
  `sku_prefix` varchar(191) DEFAULT NULL,
  `enable_product_expiry` tinyint(1) NOT NULL DEFAULT 0,
  `expiry_type` enum('add_expiry','add_manufacturing') NOT NULL DEFAULT 'add_expiry',
  `on_product_expiry` enum('keep_selling','stop_selling','auto_delete') NOT NULL DEFAULT 'keep_selling',
  `stop_selling_before` int(11) NOT NULL COMMENT 'Stop selling expied item n days before expiry',
  `enable_tooltip` tinyint(1) NOT NULL DEFAULT 1,
  `purchase_in_diff_currency` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Allow purchase to be in different currency then the business currency',
  `purchase_currency_id` int(10) UNSIGNED DEFAULT NULL,
  `p_exchange_rate` decimal(20,3) NOT NULL DEFAULT 1.000,
  `transaction_edit_days` int(10) UNSIGNED NOT NULL DEFAULT 30,
  `stock_expiry_alert_days` int(10) UNSIGNED NOT NULL DEFAULT 30,
  `keyboard_shortcuts` text DEFAULT NULL,
  `pos_settings` text DEFAULT NULL,
  `weighing_scale_setting` text NOT NULL COMMENT 'used to store the configuration of weighing scale',
  `enable_brand` tinyint(1) NOT NULL DEFAULT 1,
  `enable_category` tinyint(1) NOT NULL DEFAULT 1,
  `enable_sub_category` tinyint(1) NOT NULL DEFAULT 1,
  `enable_price_tax` tinyint(1) NOT NULL DEFAULT 1,
  `enable_purchase_status` tinyint(1) DEFAULT 1,
  `enable_lot_number` tinyint(1) NOT NULL DEFAULT 0,
  `default_unit` int(11) DEFAULT NULL,
  `enable_sub_units` tinyint(1) NOT NULL DEFAULT 0,
  `enable_racks` tinyint(1) NOT NULL DEFAULT 0,
  `enable_row` tinyint(1) NOT NULL DEFAULT 0,
  `enable_position` tinyint(1) NOT NULL DEFAULT 0,
  `enable_editing_product_from_purchase` tinyint(1) NOT NULL DEFAULT 1,
  `sales_cmsn_agnt` enum('logged_in_user','user','cmsn_agnt') DEFAULT NULL,
  `item_addition_method` tinyint(1) NOT NULL DEFAULT 1,
  `enable_inline_tax` tinyint(1) NOT NULL DEFAULT 1,
  `currency_symbol_placement` enum('before','after') NOT NULL DEFAULT 'before',
  `enabled_modules` text DEFAULT NULL,
  `date_format` varchar(191) NOT NULL DEFAULT 'm/d/Y',
  `time_format` enum('12','24') NOT NULL DEFAULT '24',
  `currency_precision` tinyint(4) NOT NULL DEFAULT 2,
  `quantity_precision` tinyint(4) NOT NULL DEFAULT 2,
  `ref_no_prefixes` text DEFAULT NULL,
  `theme_color` char(20) DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `enable_rp` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'rp is the short form of reward points',
  `rp_name` varchar(191) DEFAULT NULL COMMENT 'rp is the short form of reward points',
  `amount_for_unit_rp` decimal(22,4) NOT NULL DEFAULT 1.0000 COMMENT 'rp is the short form of reward points',
  `min_order_total_for_rp` decimal(22,4) NOT NULL DEFAULT 1.0000 COMMENT 'rp is the short form of reward points',
  `max_rp_per_order` int(11) DEFAULT NULL COMMENT 'rp is the short form of reward points',
  `redeem_amount_per_unit_rp` decimal(22,4) NOT NULL DEFAULT 1.0000 COMMENT 'rp is the short form of reward points',
  `min_order_total_for_redeem` decimal(22,4) NOT NULL DEFAULT 1.0000 COMMENT 'rp is the short form of reward points',
  `min_redeem_point` int(11) DEFAULT NULL COMMENT 'rp is the short form of reward points',
  `max_redeem_point` int(11) DEFAULT NULL COMMENT 'rp is the short form of reward points',
  `rp_expiry_period` int(11) DEFAULT NULL COMMENT 'rp is the short form of reward points',
  `rp_expiry_type` enum('month','year') NOT NULL DEFAULT 'year' COMMENT 'rp is the short form of reward points',
  `email_settings` text DEFAULT NULL,
  `sms_settings` text DEFAULT NULL,
  `custom_labels` text DEFAULT NULL,
  `common_settings` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `business`
--

INSERT INTO `business` (`id`, `name`, `currency_id`, `start_date`, `tax_number_1`, `tax_label_1`, `tax_number_2`, `tax_label_2`, `code_label_1`, `code_1`, `code_label_2`, `code_2`, `default_sales_tax`, `default_profit_percent`, `owner_id`, `time_zone`, `fy_start_month`, `accounting_method`, `default_sales_discount`, `sell_price_tax`, `logo`, `sku_prefix`, `enable_product_expiry`, `expiry_type`, `on_product_expiry`, `stop_selling_before`, `enable_tooltip`, `purchase_in_diff_currency`, `purchase_currency_id`, `p_exchange_rate`, `transaction_edit_days`, `stock_expiry_alert_days`, `keyboard_shortcuts`, `pos_settings`, `weighing_scale_setting`, `enable_brand`, `enable_category`, `enable_sub_category`, `enable_price_tax`, `enable_purchase_status`, `enable_lot_number`, `default_unit`, `enable_sub_units`, `enable_racks`, `enable_row`, `enable_position`, `enable_editing_product_from_purchase`, `sales_cmsn_agnt`, `item_addition_method`, `enable_inline_tax`, `currency_symbol_placement`, `enabled_modules`, `date_format`, `time_format`, `currency_precision`, `quantity_precision`, `ref_no_prefixes`, `theme_color`, `created_by`, `enable_rp`, `rp_name`, `amount_for_unit_rp`, `min_order_total_for_rp`, `max_rp_per_order`, `redeem_amount_per_unit_rp`, `min_order_total_for_redeem`, `min_redeem_point`, `max_redeem_point`, `rp_expiry_period`, `rp_expiry_type`, `email_settings`, `sms_settings`, `custom_labels`, `common_settings`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'M/S ZARA TRADERS', 134, '2026-10-29', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 25.00, 1, 'Asia/Dhaka', 1, 'fifo', 0.00, 'includes', NULL, NULL, 0, 'add_expiry', 'keep_selling', 0, 1, 0, NULL, 1.000, 30, 30, '{\"pos\":{\"express_checkout\":\"shift+e\",\"pay_n_ckeckout\":\"shift+p\",\"draft\":\"shift+d\",\"cancel\":\"shift+c\",\"recent_product_quantity\":\"f2\",\"weighing_scale\":null,\"edit_discount\":\"shift+i\",\"edit_order_tax\":\"shift+t\",\"add_payment_row\":\"shift+r\",\"finalize_payment\":\"shift+f\",\"add_new_product\":\"f4\"}}', '{\"amount_rounding_method\":null,\"allow_overselling\":\"1\",\"enable_sales_order\":\"1\",\"cmmsn_calculation_type\":\"invoice_value\",\"razor_pay_key_id\":null,\"razor_pay_key_secret\":null,\"stripe_public_key\":null,\"stripe_secret_key\":null,\"display_screen_heading\":null,\"cash_denominations\":null,\"enable_cash_denomination_on\":\"pos_screen\",\"disable_pay_checkout\":0,\"disable_draft\":0,\"disable_express_checkout\":0,\"hide_product_suggestion\":0,\"hide_recent_trans\":0,\"disable_discount\":0,\"disable_order_tax\":0,\"is_pos_subtotal_editable\":0}', '{\"label_prefix\":null,\"product_sku_length\":\"4\",\"qty_length\":\"3\",\"qty_length_decimal\":\"2\"}', 1, 1, 1, 1, 0, 0, NULL, 0, 0, 0, 0, 1, NULL, 1, 0, 'after', '[\"purchases\",\"add_sale\",\"pos_sale\",\"stock_transfers\",\"stock_adjustment\",\"expenses\",\"account\",\"tables\",\"types_of_service\"]', 'd-m-Y', '12', 2, 2, '{\"purchase\":\"PO\",\"purchase_return\":null,\"purchase_requisition\":null,\"purchase_order\":null,\"stock_transfer\":\"ST\",\"stock_adjustment\":\"SA\",\"sell_return\":\"CN\",\"expense\":\"EP\",\"contacts\":\"CO\",\"purchase_payment\":\"PP\",\"sell_payment\":\"SP\",\"expense_payment\":null,\"business_location\":\"BL\",\"username\":null,\"subscription\":null,\"draft\":null,\"sales_order\":null}', 'pink', NULL, 0, NULL, 1.0000, 1.0000, NULL, 1.0000, 1.0000, NULL, NULL, NULL, 'year', '{\"mail_driver\":\"smtp\",\"mail_host\":null,\"mail_port\":null,\"mail_username\":null,\"mail_password\":null,\"mail_encryption\":null,\"mail_from_address\":null,\"mail_from_name\":null}', '{\"sms_service\":\"other\",\"nexmo_key\":null,\"nexmo_secret\":null,\"nexmo_from\":null,\"twilio_sid\":null,\"twilio_token\":null,\"twilio_from\":null,\"url\":null,\"send_to_param_name\":\"to\",\"send_to_param_type\":\"string\",\"msg_param_name\":\"text\",\"request_method\":\"post\",\"data_parameter_type\":\"form-data\",\"header_1\":null,\"header_val_1\":null,\"header_2\":null,\"header_val_2\":null,\"header_3\":null,\"header_val_3\":null,\"param_1\":null,\"param_val_1\":null,\"param_2\":null,\"param_val_2\":null,\"param_3\":null,\"param_val_3\":null,\"param_4\":null,\"param_val_4\":null,\"param_5\":null,\"param_val_5\":null,\"param_6\":null,\"param_val_6\":null,\"param_7\":null,\"param_val_7\":null,\"param_8\":null,\"param_val_8\":null,\"param_9\":null,\"param_val_9\":null,\"param_10\":null,\"param_val_10\":null}', '{\"payments\":{\"custom_pay_1\":\"Bikash\",\"custom_pay_2\":\"Nagad\",\"custom_pay_3\":\"Rocket\",\"custom_pay_4\":\"IFIC Bank\",\"custom_pay_5\":null,\"custom_pay_6\":null,\"custom_pay_7\":null},\"contact\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null,\"custom_field_5\":null,\"custom_field_6\":null,\"custom_field_7\":null,\"custom_field_8\":null,\"custom_field_9\":null,\"custom_field_10\":null},\"product\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null,\"custom_field_5\":null,\"custom_field_6\":null,\"custom_field_7\":null,\"custom_field_8\":null,\"custom_field_9\":null,\"custom_field_10\":null,\"custom_field_11\":null,\"custom_field_12\":null,\"custom_field_13\":null,\"custom_field_14\":null,\"custom_field_15\":null,\"custom_field_16\":null,\"custom_field_17\":null,\"custom_field_18\":null,\"custom_field_19\":null,\"custom_field_20\":null},\"product_cf_details\":{\"1\":{\"type\":null,\"dropdown_options\":null},\"2\":{\"type\":null,\"dropdown_options\":null},\"3\":{\"type\":null,\"dropdown_options\":null},\"4\":{\"type\":null,\"dropdown_options\":null},\"5\":{\"type\":null,\"dropdown_options\":null},\"6\":{\"type\":null,\"dropdown_options\":null},\"7\":{\"type\":null,\"dropdown_options\":null},\"8\":{\"type\":null,\"dropdown_options\":null},\"9\":{\"type\":null,\"dropdown_options\":null},\"10\":{\"type\":null,\"dropdown_options\":null},\"11\":{\"type\":null,\"dropdown_options\":null},\"12\":{\"type\":null,\"dropdown_options\":null},\"13\":{\"type\":null,\"dropdown_options\":null},\"14\":{\"type\":null,\"dropdown_options\":null},\"15\":{\"type\":null,\"dropdown_options\":null},\"16\":{\"type\":null,\"dropdown_options\":null},\"17\":{\"type\":null,\"dropdown_options\":null},\"18\":{\"type\":null,\"dropdown_options\":null},\"19\":{\"type\":null,\"dropdown_options\":null},\"20\":{\"type\":null,\"dropdown_options\":null}},\"location\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null},\"user\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null},\"purchase\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null},\"purchase_shipping\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null,\"custom_field_5\":null},\"sell\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null},\"shipping\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null,\"custom_field_5\":null},\"types_of_service\":{\"custom_field_1\":null,\"custom_field_2\":null,\"custom_field_3\":null,\"custom_field_4\":null,\"custom_field_5\":null,\"custom_field_6\":null}}', '{\"is_product_image_required\":\"1\",\"default_credit_limit\":null,\"enable_purchase_order\":\"1\",\"default_datatable_page_entries\":\"50\"}', 1, '2026-10-29 19:22:20', '2026-10-31 14:19:08');

-- --------------------------------------------------------

--
-- Table structure for table `business_locations`
--

CREATE TABLE `business_locations` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `location_id` varchar(191) DEFAULT NULL,
  `name` varchar(256) NOT NULL,
  `landmark` text DEFAULT NULL,
  `country` varchar(100) NOT NULL,
  `state` varchar(100) NOT NULL,
  `city` varchar(100) NOT NULL,
  `zip_code` char(7) NOT NULL,
  `invoice_scheme_id` int(10) UNSIGNED NOT NULL,
  `sale_invoice_scheme_id` int(11) DEFAULT NULL,
  `invoice_layout_id` int(10) UNSIGNED NOT NULL,
  `sale_invoice_layout_id` int(11) DEFAULT NULL,
  `selling_price_group_id` int(11) DEFAULT NULL,
  `print_receipt_on_invoice` tinyint(1) DEFAULT 1,
  `receipt_printer_type` enum('browser','printer') NOT NULL DEFAULT 'browser',
  `printer_id` int(11) DEFAULT NULL,
  `mobile` varchar(191) DEFAULT NULL,
  `alternate_number` varchar(191) DEFAULT NULL,
  `email` varchar(191) DEFAULT NULL,
  `website` varchar(191) DEFAULT NULL,
  `featured_products` text DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `default_payment_accounts` text DEFAULT NULL,
  `custom_field1` varchar(191) DEFAULT NULL,
  `custom_field2` varchar(191) DEFAULT NULL,
  `custom_field3` varchar(191) DEFAULT NULL,
  `custom_field4` varchar(191) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `business_locations`
--

INSERT INTO `business_locations` (`id`, `business_id`, `location_id`, `name`, `landmark`, `country`, `state`, `city`, `zip_code`, `invoice_scheme_id`, `sale_invoice_scheme_id`, `invoice_layout_id`, `sale_invoice_layout_id`, `selling_price_group_id`, `print_receipt_on_invoice`, `receipt_printer_type`, `printer_id`, `mobile`, `alternate_number`, `email`, `website`, `featured_products`, `is_active`, `default_payment_accounts`, `custom_field1`, `custom_field2`, `custom_field3`, `custom_field4`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'BL0001', 'M/S ZARA TRADERS', 'College More', 'Bangladesh', 'Bholahat', 'Chapainawabganj', '0', 1, 1, 1, 1, NULL, 1, 'browser', NULL, '01923817560', NULL, NULL, NULL, NULL, 1, '{\"cash\":{\"is_enabled\":\"1\",\"account\":\"1\"},\"card\":{\"is_enabled\":\"1\",\"account\":\"2\"},\"cheque\":{\"is_enabled\":\"1\",\"account\":\"2\"},\"bank_transfer\":{\"is_enabled\":\"1\",\"account\":\"2\"},\"other\":{\"account\":null},\"custom_pay_1\":{\"is_enabled\":\"1\",\"account\":\"3\"},\"custom_pay_2\":{\"is_enabled\":\"1\",\"account\":\"4\"},\"custom_pay_3\":{\"is_enabled\":\"1\",\"account\":\"5\"},\"custom_pay_4\":{\"account\":null},\"custom_pay_5\":{\"account\":null},\"custom_pay_6\":{\"account\":null},\"custom_pay_7\":{\"account\":null}}', NULL, NULL, NULL, NULL, NULL, '2026-10-29 19:22:21', '2026-10-30 10:49:12');

-- --------------------------------------------------------

--
-- Table structure for table `cash_denominations`
--

CREATE TABLE `cash_denominations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `business_id` int(11) NOT NULL,
  `amount` decimal(22,4) NOT NULL,
  `total_count` int(11) NOT NULL,
  `model_type` varchar(191) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `cash_registers`
--

CREATE TABLE `cash_registers` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `location_id` int(11) DEFAULT NULL,
  `user_id` int(10) UNSIGNED DEFAULT NULL,
  `status` enum('close','open') NOT NULL DEFAULT 'open',
  `closed_at` datetime DEFAULT NULL,
  `closing_amount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `total_card_slips` int(11) NOT NULL DEFAULT 0,
  `total_cheques` int(11) NOT NULL DEFAULT 0,
  `denominations` text DEFAULT NULL,
  `closing_note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cash_registers`
--

INSERT INTO `cash_registers` (`id`, `business_id`, `location_id`, `user_id`, `status`, `closed_at`, `closing_amount`, `total_card_slips`, `total_cheques`, `denominations`, `closing_note`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 'close', '2026-11-01 08:25:40', 0.0000, 0, 0, NULL, NULL, '2026-10-30 11:09:00', '2026-11-01 02:25:40'),
(2, 1, 1, 1, 'close', '2026-11-01 21:57:14', 550.0000, 0, 0, NULL, NULL, '2026-11-01 02:26:00', '2026-11-01 15:57:14'),
(3, 1, 1, 1, 'close', '2026-11-06 09:06:31', 800.0000, 0, 0, NULL, NULL, '2026-11-02 02:59:00', '2026-11-06 03:06:31'),
(4, 1, 1, 1, 'close', '2026-11-24 12:18:24', 0.0000, 0, 0, NULL, NULL, '2026-11-06 03:06:00', '2026-11-24 06:18:24'),
(5, 1, 1, 2, 'close', '2026-11-06 22:24:44', 0.0000, 0, 0, NULL, NULL, '2026-11-06 16:24:00', '2026-11-06 16:24:44'),
(6, 1, 1, 1, 'open', NULL, 0.0000, 0, 0, NULL, NULL, '2026-11-24 06:18:00', '2026-11-24 06:18:32'),
(7, 1, 1, 2, 'open', NULL, 0.0000, 0, 0, NULL, NULL, '2026-12-15 15:01:00', '2026-12-15 15:01:26');

-- --------------------------------------------------------

--
-- Table structure for table `cash_register_transactions`
--

CREATE TABLE `cash_register_transactions` (
  `id` int(10) UNSIGNED NOT NULL,
  `cash_register_id` int(10) UNSIGNED NOT NULL,
  `amount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `pay_method` varchar(191) DEFAULT NULL,
  `type` enum('debit','credit') NOT NULL,
  `transaction_type` varchar(191) DEFAULT NULL,
  `transaction_id` int(11) DEFAULT NULL,
  `transaction_payment_id` int(10) UNSIGNED DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `cash_register_transactions`
--

INSERT INTO `cash_register_transactions` (`id`, `cash_register_id`, `amount`, `pay_method`, `type`, `transaction_type`, `transaction_id`, `transaction_payment_id`, `created_at`, `updated_at`) VALUES
(1, 2, 500.0000, 'cash', 'credit', 'initial', NULL, NULL, '2026-11-01 02:26:09', '2026-11-01 02:26:09'),
(2, 2, 50.0000, 'cash', 'debit', 'expense', 73, NULL, '2026-11-01 04:07:56', '2026-11-01 04:07:56'),
(3, 2, 500.0000, 'cash', 'credit', 'sell', 78, NULL, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(4, 2, -400.0000, 'cash', 'credit', 'sell', 78, NULL, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(5, 3, 800.0000, 'cash', 'credit', 'initial', NULL, NULL, '2026-11-02 02:59:02', '2026-11-02 02:59:02'),
(6, 7, 10000.0000, 'cash', 'credit', 'initial', NULL, NULL, '2026-12-15 15:01:26', '2026-12-15 15:01:26'),
(7, 7, 3200.0000, 'cash', 'credit', 'sell', 90, NULL, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `categories`
--

CREATE TABLE `categories` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `short_code` varchar(191) DEFAULT NULL,
  `parent_id` int(11) NOT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `category_type` varchar(191) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `slug` varchar(191) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `categories`
--

INSERT INTO `categories` (`id`, `name`, `business_id`, `short_code`, `parent_id`, `created_by`, `category_type`, `description`, `slug`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 'Paints', 1, NULL, 0, 1, 'product', NULL, NULL, NULL, '2026-10-30 12:08:46', '2026-10-30 12:38:43'),
(2, 'Paint Brush', 1, NULL, 0, 1, 'product', NULL, NULL, NULL, '2026-10-30 12:39:17', '2026-10-30 12:39:17'),
(3, 'Paint Accesories', 1, NULL, 0, 1, 'product', NULL, NULL, NULL, '2026-10-30 13:50:00', '2026-10-30 13:50:00');

-- --------------------------------------------------------

--
-- Table structure for table `categorizables`
--

CREATE TABLE `categorizables` (
  `category_id` int(11) NOT NULL,
  `categorizable_type` varchar(191) NOT NULL,
  `categorizable_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `contacts`
--

CREATE TABLE `contacts` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `type` varchar(191) NOT NULL,
  `contact_type` varchar(191) DEFAULT NULL,
  `land_mark` varchar(191) DEFAULT NULL,
  `street_name` varchar(191) DEFAULT NULL,
  `building_number` varchar(191) DEFAULT NULL,
  `additional_number` varchar(191) DEFAULT NULL,
  `supplier_business_name` varchar(191) DEFAULT NULL,
  `name` varchar(191) DEFAULT NULL,
  `prefix` varchar(191) DEFAULT NULL,
  `first_name` varchar(191) DEFAULT NULL,
  `middle_name` varchar(191) DEFAULT NULL,
  `last_name` varchar(191) DEFAULT NULL,
  `email` varchar(191) DEFAULT NULL,
  `contact_id` varchar(191) DEFAULT NULL,
  `contact_status` varchar(191) NOT NULL DEFAULT 'active',
  `tax_number` varchar(191) DEFAULT NULL,
  `city` varchar(191) DEFAULT NULL,
  `state` varchar(191) DEFAULT NULL,
  `country` varchar(191) DEFAULT NULL,
  `address_line_1` text DEFAULT NULL,
  `address_line_2` text DEFAULT NULL,
  `zip_code` varchar(191) DEFAULT NULL,
  `dob` date DEFAULT NULL,
  `mobile` varchar(191) NOT NULL,
  `landline` varchar(191) DEFAULT NULL,
  `alternate_number` varchar(191) DEFAULT NULL,
  `pay_term_number` int(11) DEFAULT NULL,
  `pay_term_type` enum('days','months') DEFAULT NULL,
  `credit_limit` decimal(22,4) DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `balance` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `total_rp` int(11) NOT NULL DEFAULT 0 COMMENT 'rp is the short form of reward points',
  `total_rp_used` int(11) NOT NULL DEFAULT 0 COMMENT 'rp is the short form of reward points',
  `total_rp_expired` int(11) NOT NULL DEFAULT 0 COMMENT 'rp is the short form of reward points',
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `shipping_address` text DEFAULT NULL,
  `shipping_custom_field_details` longtext DEFAULT NULL,
  `is_export` tinyint(1) NOT NULL DEFAULT 0,
  `export_custom_field_1` varchar(191) DEFAULT NULL,
  `export_custom_field_2` varchar(191) DEFAULT NULL,
  `export_custom_field_3` varchar(191) DEFAULT NULL,
  `export_custom_field_4` varchar(191) DEFAULT NULL,
  `export_custom_field_5` varchar(191) DEFAULT NULL,
  `export_custom_field_6` varchar(191) DEFAULT NULL,
  `position` varchar(191) DEFAULT NULL,
  `customer_group_id` int(11) DEFAULT NULL,
  `custom_field1` varchar(191) DEFAULT NULL,
  `custom_field2` varchar(191) DEFAULT NULL,
  `custom_field3` varchar(191) DEFAULT NULL,
  `custom_field4` varchar(191) DEFAULT NULL,
  `custom_field5` varchar(191) DEFAULT NULL,
  `custom_field6` varchar(191) DEFAULT NULL,
  `custom_field7` varchar(191) DEFAULT NULL,
  `custom_field8` varchar(191) DEFAULT NULL,
  `custom_field9` varchar(191) DEFAULT NULL,
  `custom_field10` varchar(191) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `contacts`
--

INSERT INTO `contacts` (`id`, `business_id`, `type`, `contact_type`, `land_mark`, `street_name`, `building_number`, `additional_number`, `supplier_business_name`, `name`, `prefix`, `first_name`, `middle_name`, `last_name`, `email`, `contact_id`, `contact_status`, `tax_number`, `city`, `state`, `country`, `address_line_1`, `address_line_2`, `zip_code`, `dob`, `mobile`, `landline`, `alternate_number`, `pay_term_number`, `pay_term_type`, `credit_limit`, `created_by`, `balance`, `total_rp`, `total_rp_used`, `total_rp_expired`, `is_default`, `shipping_address`, `shipping_custom_field_details`, `is_export`, `export_custom_field_1`, `export_custom_field_2`, `export_custom_field_3`, `export_custom_field_4`, `export_custom_field_5`, `export_custom_field_6`, `position`, `customer_group_id`, `custom_field1`, `custom_field2`, `custom_field3`, `custom_field4`, `custom_field5`, `custom_field6`, `custom_field7`, `custom_field8`, `custom_field9`, `custom_field10`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'customer', NULL, NULL, NULL, NULL, NULL, NULL, 'Walk-In Customer', NULL, NULL, NULL, NULL, NULL, 'CO0001', 'active', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '', NULL, NULL, NULL, NULL, 0.0000, 1, 0.0000, 0, 0, 0, 1, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(2, 1, 'supplier', 'business', NULL, NULL, NULL, NULL, 'Rainbow Paints', '', NULL, NULL, NULL, NULL, NULL, 'CO0002', 'active', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '01894846120', NULL, NULL, NULL, NULL, NULL, 1, 0.0000, 0, 0, 0, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:04:17', '2026-10-30 13:04:17'),
(3, 1, 'customer', 'individual', NULL, NULL, NULL, NULL, NULL, 'Hasibul reza', NULL, 'Hasibul', NULL, 'reza', 'jahangirreza.jr@gmail.com', 'CO0003', 'active', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '01754885444', NULL, NULL, NULL, NULL, NULL, 1, 0.0000, 0, 0, 0, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 06:01:39', '2026-10-31 06:01:39'),
(4, 1, 'customer', 'individual', NULL, NULL, NULL, NULL, NULL, 'SR HASIBUL REZA', 'SR', 'HASIBUL', NULL, 'REZA', NULL, 'CO0004', 'active', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '01805200270', NULL, NULL, NULL, NULL, NULL, 1, 0.0000, 0, 0, 0, 0, NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 03:14:01', '2026-11-02 03:14:01');

-- --------------------------------------------------------

--
-- Table structure for table `currencies`
--

CREATE TABLE `currencies` (
  `id` int(10) UNSIGNED NOT NULL,
  `country` varchar(100) NOT NULL,
  `currency` varchar(100) NOT NULL,
  `code` varchar(25) NOT NULL,
  `symbol` varchar(25) NOT NULL,
  `thousand_separator` varchar(10) NOT NULL,
  `decimal_separator` varchar(10) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `currencies`
--

INSERT INTO `currencies` (`id`, `country`, `currency`, `code`, `symbol`, `thousand_separator`, `decimal_separator`, `created_at`, `updated_at`) VALUES
(1, 'Albania', 'Leke', 'ALL', 'Lek', ',', '.', NULL, NULL),
(2, 'America', 'Dollars', 'USD', '$', ',', '.', NULL, NULL),
(3, 'Afghanistan', 'Afghanis', 'AF', '؋', ',', '.', NULL, NULL),
(4, 'Argentina', 'Pesos', 'ARS', '$', ',', '.', NULL, NULL),
(5, 'Aruba', 'Guilders', 'AWG', 'ƒ', ',', '.', NULL, NULL),
(6, 'Australia', 'Dollars', 'AUD', '$', ',', '.', NULL, NULL),
(7, 'Azerbaijan', 'New Manats', 'AZ', 'ман', ',', '.', NULL, NULL),
(8, 'Bahamas', 'Dollars', 'BSD', '$', ',', '.', NULL, NULL),
(9, 'Barbados', 'Dollars', 'BBD', '$', ',', '.', NULL, NULL),
(10, 'Belarus', 'Rubles', 'BYR', 'p.', ',', '.', NULL, NULL),
(11, 'Belgium', 'Euro', 'EUR', '€', ',', '.', NULL, NULL),
(12, 'Beliz', 'Dollars', 'BZD', 'BZ$', ',', '.', NULL, NULL),
(13, 'Bermuda', 'Dollars', 'BMD', '$', ',', '.', NULL, NULL),
(14, 'Bolivia', 'Bolivianos', 'BOB', '$b', ',', '.', NULL, NULL),
(15, 'Bosnia and Herzegovina', 'Convertible Marka', 'BAM', 'KM', ',', '.', NULL, NULL),
(16, 'Botswana', 'Pula\'s', 'BWP', 'P', ',', '.', NULL, NULL),
(17, 'Bulgaria', 'Leva', 'BG', 'лв', ',', '.', NULL, NULL),
(18, 'Brazil', 'Reais', 'BRL', 'R$', ',', '.', NULL, NULL),
(19, 'Britain [United Kingdom]', 'Pounds', 'GBP', '£', ',', '.', NULL, NULL),
(20, 'Brunei Darussalam', 'Dollars', 'BND', '$', ',', '.', NULL, NULL),
(21, 'Cambodia', 'Riels', 'KHR', '៛', ',', '.', NULL, NULL),
(22, 'Canada', 'Dollars', 'CAD', '$', ',', '.', NULL, NULL),
(23, 'Cayman Islands', 'Dollars', 'KYD', '$', ',', '.', NULL, NULL),
(24, 'Chile', 'Pesos', 'CLP', '$', ',', '.', NULL, NULL),
(25, 'China', 'Yuan Renminbi', 'CNY', '¥', ',', '.', NULL, NULL),
(26, 'Colombia', 'Pesos', 'COP', '$', ',', '.', NULL, NULL),
(27, 'Costa Rica', 'Colón', 'CRC', '₡', ',', '.', NULL, NULL),
(28, 'Croatia', 'Kuna', 'HRK', 'kn', ',', '.', NULL, NULL),
(29, 'Cuba', 'Pesos', 'CUP', '₱', ',', '.', NULL, NULL),
(30, 'Cyprus', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(31, 'Czech Republic', 'Koruny', 'CZK', 'Kč', ',', '.', NULL, NULL),
(32, 'Denmark', 'Kroner', 'DKK', 'kr', ',', '.', NULL, NULL),
(33, 'Dominican Republic', 'Pesos', 'DOP ', 'RD$', ',', '.', NULL, NULL),
(34, 'East Caribbean', 'Dollars', 'XCD', '$', ',', '.', NULL, NULL),
(35, 'Egypt', 'Pounds', 'EGP', '£', ',', '.', NULL, NULL),
(36, 'El Salvador', 'Colones', 'SVC', '$', ',', '.', NULL, NULL),
(37, 'England [United Kingdom]', 'Pounds', 'GBP', '£', ',', '.', NULL, NULL),
(38, 'Euro', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(39, 'Falkland Islands', 'Pounds', 'FKP', '£', ',', '.', NULL, NULL),
(40, 'Fiji', 'Dollars', 'FJD', '$', ',', '.', NULL, NULL),
(41, 'France', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(42, 'Ghana', 'Cedis', 'GHS', '¢', ',', '.', NULL, NULL),
(43, 'Gibraltar', 'Pounds', 'GIP', '£', ',', '.', NULL, NULL),
(44, 'Greece', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(45, 'Guatemala', 'Quetzales', 'GTQ', 'Q', ',', '.', NULL, NULL),
(46, 'Guernsey', 'Pounds', 'GGP', '£', ',', '.', NULL, NULL),
(47, 'Guyana', 'Dollars', 'GYD', '$', ',', '.', NULL, NULL),
(48, 'Holland [Netherlands]', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(49, 'Honduras', 'Lempiras', 'HNL', 'L', ',', '.', NULL, NULL),
(50, 'Hong Kong', 'Dollars', 'HKD', '$', ',', '.', NULL, NULL),
(51, 'Hungary', 'Forint', 'HUF', 'Ft', ',', '.', NULL, NULL),
(52, 'Iceland', 'Kronur', 'ISK', 'kr', ',', '.', NULL, NULL),
(53, 'India', 'Rupees', 'INR', '₹', ',', '.', NULL, NULL),
(54, 'Indonesia', 'Rupiahs', 'IDR', 'Rp', ',', '.', NULL, NULL),
(55, 'Iran', 'Rials', 'IRR', '﷼', ',', '.', NULL, NULL),
(56, 'Ireland', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(57, 'Isle of Man', 'Pounds', 'IMP', '£', ',', '.', NULL, NULL),
(58, 'Israel', 'New Shekels', 'ILS', '₪', ',', '.', NULL, NULL),
(59, 'Italy', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(60, 'Jamaica', 'Dollars', 'JMD', 'J$', ',', '.', NULL, NULL),
(61, 'Japan', 'Yen', 'JPY', '¥', ',', '.', NULL, NULL),
(62, 'Jersey', 'Pounds', 'JEP', '£', ',', '.', NULL, NULL),
(63, 'Kazakhstan', 'Tenge', 'KZT', 'лв', ',', '.', NULL, NULL),
(64, 'Korea [North]', 'Won', 'KPW', '₩', ',', '.', NULL, NULL),
(65, 'Korea [South]', 'Won', 'KRW', '₩', ',', '.', NULL, NULL),
(66, 'Kyrgyzstan', 'Soms', 'KGS', 'лв', ',', '.', NULL, NULL),
(67, 'Laos', 'Kips', 'LAK', '₭', ',', '.', NULL, NULL),
(68, 'Latvia', 'Lati', 'LVL', 'Ls', ',', '.', NULL, NULL),
(69, 'Lebanon', 'Pounds', 'LBP', '£', ',', '.', NULL, NULL),
(70, 'Liberia', 'Dollars', 'LRD', '$', ',', '.', NULL, NULL),
(71, 'Liechtenstein', 'Switzerland Francs', 'CHF', 'CHF', ',', '.', NULL, NULL),
(72, 'Lithuania', 'Litai', 'LTL', 'Lt', ',', '.', NULL, NULL),
(73, 'Luxembourg', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(74, 'Macedonia', 'Denars', 'MKD', 'ден', ',', '.', NULL, NULL),
(75, 'Malaysia', 'Ringgits', 'MYR', 'RM', ',', '.', NULL, NULL),
(76, 'Malta', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(77, 'Mauritius', 'Rupees', 'MUR', '₨', ',', '.', NULL, NULL),
(78, 'Mexico', 'Pesos', 'MXN', '$', ',', '.', NULL, NULL),
(79, 'Mongolia', 'Tugriks', 'MNT', '₮', ',', '.', NULL, NULL),
(80, 'Mozambique', 'Meticais', 'MZ', 'MT', ',', '.', NULL, NULL),
(81, 'Namibia', 'Dollars', 'NAD', '$', ',', '.', NULL, NULL),
(82, 'Nepal', 'Rupees', 'NPR', '₨', ',', '.', NULL, NULL),
(83, 'Netherlands Antilles', 'Guilders', 'ANG', 'ƒ', ',', '.', NULL, NULL),
(84, 'Netherlands', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(85, 'New Zealand', 'Dollars', 'NZD', '$', ',', '.', NULL, NULL),
(86, 'Nicaragua', 'Cordobas', 'NIO', 'C$', ',', '.', NULL, NULL),
(87, 'Nigeria', 'Nairas', 'NGN', '₦', ',', '.', NULL, NULL),
(88, 'North Korea', 'Won', 'KPW', '₩', ',', '.', NULL, NULL),
(89, 'Norway', 'Krone', 'NOK', 'kr', ',', '.', NULL, NULL),
(90, 'Oman', 'Rials', 'OMR', '﷼', ',', '.', NULL, NULL),
(91, 'Pakistan', 'Rupees', 'PKR', '₨', ',', '.', NULL, NULL),
(92, 'Panama', 'Balboa', 'PAB', 'B/.', ',', '.', NULL, NULL),
(93, 'Paraguay', 'Guarani', 'PYG', 'Gs', ',', '.', NULL, NULL),
(94, 'Peru', 'Nuevos Soles', 'PE', 'S/.', ',', '.', NULL, NULL),
(95, 'Philippines', 'Pesos', 'PHP', 'Php', ',', '.', NULL, NULL),
(96, 'Poland', 'Zlotych', 'PL', 'zł', ',', '.', NULL, NULL),
(97, 'Qatar', 'Rials', 'QAR', '﷼', ',', '.', NULL, NULL),
(98, 'Romania', 'New Lei', 'RO', 'lei', ',', '.', NULL, NULL),
(99, 'Russia', 'Rubles', 'RUB', 'руб', ',', '.', NULL, NULL),
(100, 'Saint Helena', 'Pounds', 'SHP', '£', ',', '.', NULL, NULL),
(101, 'Saudi Arabia', 'Riyals', 'SAR', '﷼', ',', '.', NULL, NULL),
(102, 'Serbia', 'Dinars', 'RSD', 'Дин.', ',', '.', NULL, NULL),
(103, 'Seychelles', 'Rupees', 'SCR', '₨', ',', '.', NULL, NULL),
(104, 'Singapore', 'Dollars', 'SGD', '$', ',', '.', NULL, NULL),
(105, 'Slovenia', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(106, 'Solomon Islands', 'Dollars', 'SBD', '$', ',', '.', NULL, NULL),
(107, 'Somalia', 'Shillings', 'SOS', 'S', ',', '.', NULL, NULL),
(108, 'South Africa', 'Rand', 'ZAR', 'R', ',', '.', NULL, NULL),
(109, 'South Korea', 'Won', 'KRW', '₩', ',', '.', NULL, NULL),
(110, 'Spain', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(111, 'Sri Lanka', 'Rupees', 'LKR', '₨', ',', '.', NULL, NULL),
(112, 'Sweden', 'Kronor', 'SEK', 'kr', ',', '.', NULL, NULL),
(113, 'Switzerland', 'Francs', 'CHF', 'CHF', ',', '.', NULL, NULL),
(114, 'Suriname', 'Dollars', 'SRD', '$', ',', '.', NULL, NULL),
(115, 'Syria', 'Pounds', 'SYP', '£', ',', '.', NULL, NULL),
(116, 'Taiwan', 'New Dollars', 'TWD', 'NT$', ',', '.', NULL, NULL),
(117, 'Thailand', 'Baht', 'THB', '฿', ',', '.', NULL, NULL),
(118, 'Trinidad and Tobago', 'Dollars', 'TTD', 'TT$', ',', '.', NULL, NULL),
(119, 'Turkey', 'Lira', 'TRY', 'TL', ',', '.', NULL, NULL),
(120, 'Turkey', 'Liras', 'TRL', '£', ',', '.', NULL, NULL),
(121, 'Tuvalu', 'Dollars', 'TVD', '$', ',', '.', NULL, NULL),
(122, 'Ukraine', 'Hryvnia', 'UAH', '₴', ',', '.', NULL, NULL),
(123, 'United Kingdom', 'Pounds', 'GBP', '£', ',', '.', NULL, NULL),
(124, 'United States of America', 'Dollars', 'USD', '$', ',', '.', NULL, NULL),
(125, 'Uruguay', 'Pesos', 'UYU', '$U', ',', '.', NULL, NULL),
(126, 'Uzbekistan', 'Sums', 'UZS', 'лв', ',', '.', NULL, NULL),
(127, 'Vatican City', 'Euro', 'EUR', '€', '.', ',', NULL, NULL),
(128, 'Venezuela', 'Bolivares Fuertes', 'VEF', 'Bs', ',', '.', NULL, NULL),
(129, 'Vietnam', 'Dong', 'VND', '₫', ',', '.', NULL, NULL),
(130, 'Yemen', 'Rials', 'YER', '﷼', ',', '.', NULL, NULL),
(131, 'Zimbabwe', 'Zimbabwe Dollars', 'ZWD', 'Z$', ',', '.', NULL, NULL),
(132, 'Iraq', 'Iraqi dinar', 'IQD', 'د.ع', ',', '.', NULL, NULL),
(133, 'Kenya', 'Kenyan shilling', 'KES', 'KSh', ',', '.', NULL, NULL),
(134, 'Bangladesh', 'Taka', 'BDT', '৳', ',', '.', NULL, NULL),
(135, 'Algerie', 'Algerian dinar', 'DZD', 'د.ج', ' ', '.', NULL, NULL),
(136, 'United Arab Emirates', 'United Arab Emirates dirham', 'AED', 'د.إ', ',', '.', NULL, NULL),
(137, 'Uganda', 'Uganda shillings', 'UGX', 'USh', ',', '.', NULL, NULL),
(138, 'Tanzania', 'Tanzanian shilling', 'TZS', 'TSh', ',', '.', NULL, NULL),
(139, 'Angola', 'Kwanza', 'AOA', 'Kz', ',', '.', NULL, NULL),
(140, 'Kuwait', 'Kuwaiti dinar', 'KWD', 'KD', ',', '.', NULL, NULL),
(141, 'Bahrain', 'Bahraini dinar', 'BHD', 'BD', ',', '.', NULL, NULL),
(142, 'Tunisia', 'Tunisian Dinar', 'TND', 'د.ت', ',', '.', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `customer_groups`
--

CREATE TABLE `customer_groups` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `amount` double(5,2) NOT NULL,
  `price_calculation_type` varchar(191) DEFAULT 'percentage',
  `selling_price_group_id` int(11) DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `dashboard_configurations`
--

CREATE TABLE `dashboard_configurations` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `created_by` int(11) NOT NULL,
  `name` varchar(191) NOT NULL,
  `color` varchar(191) NOT NULL,
  `configuration` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `discounts`
--

CREATE TABLE `discounts` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `business_id` int(11) NOT NULL,
  `brand_id` int(11) DEFAULT NULL,
  `category_id` int(11) DEFAULT NULL,
  `location_id` int(11) DEFAULT NULL,
  `priority` int(11) DEFAULT NULL,
  `discount_type` varchar(191) DEFAULT NULL,
  `discount_amount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `starts_at` datetime DEFAULT NULL,
  `ends_at` datetime DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `spg` varchar(100) DEFAULT NULL COMMENT 'Applicable in specified selling price group only. Use of applicable_in_spg column is discontinued',
  `applicable_in_cg` tinyint(1) DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `discount_variations`
--

CREATE TABLE `discount_variations` (
  `discount_id` int(11) NOT NULL,
  `variation_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `document_and_notes`
--

CREATE TABLE `document_and_notes` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(11) NOT NULL,
  `notable_id` int(11) NOT NULL,
  `notable_type` varchar(191) NOT NULL,
  `heading` text DEFAULT NULL,
  `description` text DEFAULT NULL,
  `is_private` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `expense_categories`
--

CREATE TABLE `expense_categories` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `code` varchar(191) DEFAULT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `group_sub_taxes`
--

CREATE TABLE `group_sub_taxes` (
  `group_tax_id` int(10) UNSIGNED NOT NULL,
  `tax_id` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `invoice_layouts`
--

CREATE TABLE `invoice_layouts` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `header_text` text DEFAULT NULL,
  `invoice_no_prefix` varchar(191) DEFAULT NULL,
  `quotation_no_prefix` varchar(191) DEFAULT NULL,
  `invoice_heading` varchar(191) DEFAULT NULL,
  `sub_heading_line1` varchar(191) DEFAULT NULL,
  `sub_heading_line2` varchar(191) DEFAULT NULL,
  `sub_heading_line3` varchar(191) DEFAULT NULL,
  `sub_heading_line4` varchar(191) DEFAULT NULL,
  `sub_heading_line5` varchar(191) DEFAULT NULL,
  `invoice_heading_not_paid` varchar(191) DEFAULT NULL,
  `invoice_heading_paid` varchar(191) DEFAULT NULL,
  `quotation_heading` varchar(191) DEFAULT NULL,
  `sub_total_label` varchar(191) DEFAULT NULL,
  `discount_label` varchar(191) DEFAULT NULL,
  `tax_label` varchar(191) DEFAULT NULL,
  `total_label` varchar(191) DEFAULT NULL,
  `round_off_label` varchar(191) DEFAULT NULL,
  `total_due_label` varchar(191) DEFAULT NULL,
  `paid_label` varchar(191) DEFAULT NULL,
  `show_client_id` tinyint(1) NOT NULL DEFAULT 0,
  `client_id_label` varchar(191) DEFAULT NULL,
  `client_tax_label` varchar(191) DEFAULT NULL,
  `date_label` varchar(191) DEFAULT NULL,
  `date_time_format` varchar(191) DEFAULT NULL,
  `show_time` tinyint(1) NOT NULL DEFAULT 1,
  `show_brand` tinyint(1) NOT NULL DEFAULT 0,
  `show_sku` tinyint(1) NOT NULL DEFAULT 1,
  `show_cat_code` tinyint(1) NOT NULL DEFAULT 1,
  `show_expiry` tinyint(1) NOT NULL DEFAULT 0,
  `show_lot` tinyint(1) NOT NULL DEFAULT 0,
  `show_image` tinyint(1) NOT NULL DEFAULT 0,
  `show_sale_description` tinyint(1) NOT NULL DEFAULT 0,
  `sales_person_label` varchar(191) DEFAULT NULL,
  `show_sales_person` tinyint(1) NOT NULL DEFAULT 0,
  `table_product_label` varchar(191) DEFAULT NULL,
  `table_qty_label` varchar(191) DEFAULT NULL,
  `table_unit_price_label` varchar(191) DEFAULT NULL,
  `table_subtotal_label` varchar(191) DEFAULT NULL,
  `cat_code_label` varchar(191) DEFAULT NULL,
  `logo` varchar(191) DEFAULT NULL,
  `show_logo` tinyint(1) NOT NULL DEFAULT 0,
  `show_business_name` tinyint(1) NOT NULL DEFAULT 0,
  `show_location_name` tinyint(1) NOT NULL DEFAULT 1,
  `show_landmark` tinyint(1) NOT NULL DEFAULT 1,
  `show_city` tinyint(1) NOT NULL DEFAULT 1,
  `show_state` tinyint(1) NOT NULL DEFAULT 1,
  `show_zip_code` tinyint(1) NOT NULL DEFAULT 1,
  `show_country` tinyint(1) NOT NULL DEFAULT 1,
  `show_mobile_number` tinyint(1) NOT NULL DEFAULT 1,
  `show_alternate_number` tinyint(1) NOT NULL DEFAULT 0,
  `show_email` tinyint(1) NOT NULL DEFAULT 0,
  `show_tax_1` tinyint(1) NOT NULL DEFAULT 1,
  `show_tax_2` tinyint(1) NOT NULL DEFAULT 0,
  `show_barcode` tinyint(1) NOT NULL DEFAULT 0,
  `show_payments` tinyint(1) NOT NULL DEFAULT 0,
  `show_customer` tinyint(1) NOT NULL DEFAULT 0,
  `customer_label` varchar(191) DEFAULT NULL,
  `commission_agent_label` varchar(191) DEFAULT NULL,
  `show_commission_agent` tinyint(1) NOT NULL DEFAULT 0,
  `show_reward_point` tinyint(1) NOT NULL DEFAULT 0,
  `highlight_color` varchar(10) DEFAULT NULL,
  `footer_text` text DEFAULT NULL,
  `module_info` text DEFAULT NULL,
  `common_settings` text DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `business_id` int(10) UNSIGNED NOT NULL,
  `show_letter_head` tinyint(1) NOT NULL DEFAULT 0,
  `letter_head` varchar(191) DEFAULT NULL,
  `show_qr_code` tinyint(1) NOT NULL DEFAULT 0,
  `qr_code_fields` text DEFAULT NULL,
  `design` varchar(190) DEFAULT 'classic',
  `cn_heading` varchar(191) DEFAULT NULL COMMENT 'cn = credit note',
  `cn_no_label` varchar(191) DEFAULT NULL,
  `cn_amount_label` varchar(191) DEFAULT NULL,
  `table_tax_headings` text DEFAULT NULL,
  `show_previous_bal` tinyint(1) NOT NULL DEFAULT 0,
  `prev_bal_label` varchar(191) DEFAULT NULL,
  `show_previous_balance_due` tinyint(1) NOT NULL DEFAULT 0,
  `previous_balance_due_label` varchar(191) DEFAULT NULL,
  `change_return_label` varchar(191) DEFAULT NULL,
  `product_custom_fields` text DEFAULT NULL,
  `contact_custom_fields` text DEFAULT NULL,
  `location_custom_fields` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `invoice_layouts`
--

INSERT INTO `invoice_layouts` (`id`, `name`, `header_text`, `invoice_no_prefix`, `quotation_no_prefix`, `invoice_heading`, `sub_heading_line1`, `sub_heading_line2`, `sub_heading_line3`, `sub_heading_line4`, `sub_heading_line5`, `invoice_heading_not_paid`, `invoice_heading_paid`, `quotation_heading`, `sub_total_label`, `discount_label`, `tax_label`, `total_label`, `round_off_label`, `total_due_label`, `paid_label`, `show_client_id`, `client_id_label`, `client_tax_label`, `date_label`, `date_time_format`, `show_time`, `show_brand`, `show_sku`, `show_cat_code`, `show_expiry`, `show_lot`, `show_image`, `show_sale_description`, `sales_person_label`, `show_sales_person`, `table_product_label`, `table_qty_label`, `table_unit_price_label`, `table_subtotal_label`, `cat_code_label`, `logo`, `show_logo`, `show_business_name`, `show_location_name`, `show_landmark`, `show_city`, `show_state`, `show_zip_code`, `show_country`, `show_mobile_number`, `show_alternate_number`, `show_email`, `show_tax_1`, `show_tax_2`, `show_barcode`, `show_payments`, `show_customer`, `customer_label`, `commission_agent_label`, `show_commission_agent`, `show_reward_point`, `highlight_color`, `footer_text`, `module_info`, `common_settings`, `is_default`, `business_id`, `show_letter_head`, `letter_head`, `show_qr_code`, `qr_code_fields`, `design`, `cn_heading`, `cn_no_label`, `cn_amount_label`, `table_tax_headings`, `show_previous_bal`, `prev_bal_label`, `show_previous_balance_due`, `previous_balance_due_label`, `change_return_label`, `product_custom_fields`, `contact_custom_fields`, `location_custom_fields`, `created_at`, `updated_at`) VALUES
(1, 'Default', NULL, 'Invoice No.', NULL, 'Invoice', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 'Subtotal', 'Discount', 'Tax', 'Total', NULL, 'Total Due', 'Total Paid', 0, NULL, NULL, 'Date', NULL, 1, 0, 1, 1, 0, 0, 0, 0, NULL, 0, 'Product', 'Quantity', 'Unit Price', 'Subtotal', NULL, NULL, 1, 0, 1, 1, 1, 1, 1, 1, 1, 0, 0, 1, 0, 0, 1, 1, 'Customer', NULL, 0, 0, '#000000', NULL, NULL, '{\"proforma_heading\":null,\"sales_order_heading\":null,\"due_date_label\":null,\"total_quantity_label\":null,\"item_discount_label\":null,\"discounted_unit_price_label\":null,\"total_items_label\":null,\"num_to_word_format\":\"international\",\"tax_summary_label\":null,\"zatca_phase\":\"phase_1\"}', 1, 1, 0, NULL, 0, NULL, 'classic', NULL, NULL, NULL, NULL, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, '2026-10-29 19:22:21', '2026-10-30 11:13:39');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_schemes`
--

CREATE TABLE `invoice_schemes` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `scheme_type` enum('blank','year') NOT NULL,
  `number_type` varchar(100) NOT NULL DEFAULT 'sequential',
  `prefix` varchar(191) DEFAULT NULL,
  `start_number` int(11) DEFAULT NULL,
  `invoice_count` int(11) NOT NULL DEFAULT 0,
  `total_digits` int(11) DEFAULT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `invoice_schemes`
--

INSERT INTO `invoice_schemes` (`id`, `business_id`, `name`, `scheme_type`, `number_type`, `prefix`, `start_number`, `invoice_count`, `total_digits`, `is_default`, `created_at`, `updated_at`) VALUES
(1, 1, 'Default', 'blank', 'sequential', NULL, 1, 3, 4, 1, '2026-10-29 19:22:21', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `media`
--

CREATE TABLE `media` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(11) NOT NULL,
  `file_name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `uploaded_by` int(11) DEFAULT NULL,
  `model_type` varchar(191) NOT NULL,
  `model_media_type` varchar(191) DEFAULT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `media`
--

INSERT INTO `media` (`id`, `business_id`, `file_name`, `description`, `uploaded_by`, `model_type`, `model_media_type`, `model_id`, `created_at`, `updated_at`) VALUES
(2, 1, '1793361215_1046021303_water-based-sealer.webp', NULL, 1, 'App\\Variation', NULL, 1, '2026-10-30 11:53:35', '2026-10-30 11:53:35'),
(3, 1, '1793363214_103777913_water-based-sealer.webp', NULL, 1, 'App\\Variation', NULL, 2, '2026-10-30 12:26:54', '2026-10-30 12:26:54'),
(4, 1, '1793363319_144363113_water-based-sealer.webp', NULL, 1, 'App\\Variation', NULL, 3, '2026-10-30 12:28:39', '2026-10-30 12:28:39'),
(5, 1, '1793366329_1951068594_weather-care-ext-sealer.webp', NULL, 1, 'App\\Variation', NULL, 4, '2026-10-30 13:18:49', '2026-10-30 13:18:49'),
(6, 1, '1793367519_464520120_weather-care-ext-sealer.webp', NULL, 1, 'App\\Variation', NULL, 5, '2026-10-30 13:38:39', '2026-10-30 13:38:39'),
(7, 1, '1793367750_1406470450_weather-care-ext-sealer.webp', NULL, 1, 'App\\Variation', NULL, 6, '2026-10-30 13:42:30', '2026-10-30 13:42:30'),
(8, 1, '1793367921_277764175_water-based-putty.webp', NULL, 1, 'App\\Variation', NULL, 7, '2026-10-30 13:45:21', '2026-10-30 13:45:21'),
(9, 1, '1793368126_802423538_water-based-putty.webp', NULL, 1, 'App\\Variation', NULL, 8, '2026-10-30 13:48:46', '2026-10-30 13:48:46'),
(10, 1, '1793416194_1830914521_download.jpg', NULL, 1, 'App\\Variation', NULL, 9, '2026-10-31 03:09:54', '2026-10-31 03:09:54'),
(11, 1, '1793416408_42127189_download.jpg', NULL, 1, 'App\\Variation', NULL, 10, '2026-10-31 03:13:28', '2026-10-31 03:13:28'),
(12, 1, '1793416629_1864704924_download.jpg', NULL, 1, 'App\\Variation', NULL, 11, '2026-10-31 03:17:09', '2026-10-31 03:17:09'),
(13, 1, '1793416785_1960666871_download.jpg', NULL, 1, 'App\\Variation', NULL, 12, '2026-10-31 03:19:45', '2026-10-31 03:19:45'),
(14, 1, '1793416983_1637932139_images.jpg', NULL, 1, 'App\\Variation', NULL, 13, '2026-10-31 03:23:03', '2026-10-31 03:23:03'),
(15, 1, '1793417264_477821930_images.jpg', NULL, 1, 'App\\Variation', NULL, 15, '2026-10-31 03:27:44', '2026-10-31 03:27:44'),
(16, 1, '1793417519_41773296_rockcem-cement-paint.webp', NULL, 1, 'App\\Variation', NULL, 16, '2026-10-31 03:31:59', '2026-10-31 03:31:59'),
(17, 1, '1793418149_495703822_rockcem-cement-paint.webp', NULL, 1, 'App\\Variation', NULL, 17, '2026-10-31 03:42:29', '2026-10-31 03:42:29'),
(18, 1, '1793418297_236872682_rockcem-cement-paint.webp', NULL, 1, 'App\\Variation', NULL, 18, '2026-10-31 03:44:57', '2026-10-31 03:44:57'),
(19, 1, '1793418606_23668581_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 19, '2026-10-31 03:50:06', '2026-10-31 03:50:06'),
(20, 1, '1793418768_1046055078_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 20, '2026-10-31 03:52:48', '2026-10-31 03:52:48'),
(21, 1, '1793419062_349067591_damp-proof-sealer.webp', NULL, 1, 'App\\Variation', NULL, 21, '2026-10-31 03:57:42', '2026-10-31 03:57:42'),
(22, 1, '1793419245_118112065_damp-proof-sealer.webp', NULL, 1, 'App\\Variation', NULL, 22, '2026-10-31 04:00:45', '2026-10-31 04:00:45'),
(23, 1, '1793419467_1642215312_images (3).jpg', NULL, 1, 'App\\Variation', NULL, 23, '2026-10-31 04:04:27', '2026-10-31 04:04:27'),
(24, 1, '1793422073_47965760_images (4).jpg', NULL, 1, 'App\\Variation', NULL, 24, '2026-10-31 04:47:53', '2026-10-31 04:47:53'),
(25, 1, '1793422438_847537372_rainbow-spray-paint.webp', NULL, 1, 'App\\Variation', NULL, 25, '2026-10-31 04:53:58', '2026-10-31 04:53:58'),
(26, 1, '1793422755_484508165_rainbow-spray-paint.webp', NULL, 1, 'App\\Variation', NULL, 26, '2026-10-31 04:59:15', '2026-10-31 04:59:15'),
(27, 1, '1793422827_885791741_rainbow-spray-paint.webp', NULL, 1, 'App\\Variation', NULL, 27, '2026-10-31 05:00:27', '2026-10-31 05:00:27'),
(28, 1, '1793422908_859143321_rainbow-spray-paint.webp', NULL, 1, 'App\\Variation', NULL, 28, '2026-10-31 05:01:48', '2026-10-31 05:01:48'),
(29, 1, '1793422983_1321393032_rainbow-spray-paint.webp', NULL, 1, 'App\\Variation', NULL, 29, '2026-10-31 05:03:03', '2026-10-31 05:03:03'),
(30, 1, '1793423117_352637447_rainbow-spray-paint.webp', NULL, 1, 'App\\Variation', NULL, 30, '2026-10-31 05:05:17', '2026-10-31 05:05:17'),
(31, 1, '1793423549_732057514_images (5).jpg', NULL, 1, 'App\\Variation', NULL, 31, '2026-10-31 05:12:29', '2026-10-31 05:12:29'),
(32, 1, '1793423751_1568310895_images (6).jpg', NULL, 1, 'App\\Variation', NULL, 32, '2026-10-31 05:15:51', '2026-10-31 05:15:51'),
(33, 1, '1793424477_1745247883_1.00.jpg', NULL, 1, 'App\\Variation', NULL, 33, '2026-10-31 05:27:57', '2026-10-31 05:27:57'),
(34, 1, '1793424567_1516219520_1.5.jpg', NULL, 1, 'App\\Variation', NULL, 34, '2026-10-31 05:29:27', '2026-10-31 05:29:27'),
(35, 1, '1793424761_1708154586_2.0.avif', NULL, 1, 'App\\Variation', NULL, 35, '2026-10-31 05:32:41', '2026-10-31 05:32:41'),
(36, 1, '1793425101_1910450436_2.0.avif', NULL, 1, 'App\\Variation', NULL, 36, '2026-10-31 05:38:21', '2026-10-31 05:38:21'),
(37, 1, '1793425299_812681864_3.0.jpg', NULL, 1, 'App\\Variation', NULL, 37, '2026-10-31 05:41:39', '2026-10-31 05:41:39'),
(38, 1, '1793425379_2058849476_4.00.jpg', NULL, 1, 'App\\Variation', NULL, 38, '2026-10-31 05:42:59', '2026-10-31 05:42:59'),
(39, 1, '1793425587_1958107771_5.0.jpg', NULL, 1, 'App\\Variation', NULL, 39, '2026-10-31 05:46:27', '2026-10-31 05:46:27'),
(40, 1, '1793425787_744376116_images (7).jpg', NULL, 1, 'App\\Variation', NULL, 40, '2026-10-31 05:49:47', '2026-10-31 05:49:47'),
(41, 1, '1793425960_1522312806_images (8).jpg', NULL, 1, 'App\\Variation', NULL, 41, '2026-10-31 05:52:40', '2026-10-31 05:52:40'),
(42, 1, '1793443698_244801364_media.jpg', NULL, 1, 'App\\User', NULL, 1, '2026-10-31 10:48:18', '2026-10-31 10:48:18'),
(43, 1, '1793444412_1024088365_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 42, '2026-10-31 11:00:12', '2026-10-31 11:00:12'),
(44, 1, '1793444591_2010707327_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 43, '2026-10-31 11:03:11', '2026-10-31 11:03:11'),
(45, 1, '1793444650_700967238_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 44, '2026-10-31 11:04:11', '2026-10-31 11:04:11'),
(46, 1, '1793444826_2031525993_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 45, '2026-10-31 11:07:06', '2026-10-31 11:07:06'),
(47, 1, '1793444916_501258682_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 46, '2026-10-31 11:08:36', '2026-10-31 11:08:36'),
(48, 1, '1793445060_1635694167_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 47, '2026-10-31 11:11:00', '2026-10-31 11:11:00'),
(49, 1, '1793445474_1013213549_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 48, '2026-10-31 11:17:54', '2026-10-31 11:17:54'),
(50, 1, '1793445542_1950081746_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 49, '2026-10-31 11:19:02', '2026-10-31 11:19:02'),
(51, 1, '1793445607_794775449_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 50, '2026-10-31 11:20:07', '2026-10-31 11:20:07'),
(52, 1, '1793445672_179745307_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 51, '2026-10-31 11:21:12', '2026-10-31 11:21:12'),
(53, 1, '1793445742_993046369_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 52, '2026-10-31 11:22:22', '2026-10-31 11:22:22'),
(54, 1, '1793445804_1666523585_f1233ec4ff53fe8709ee65123750939e04. Acroplast 18L.jpg', NULL, 1, 'App\\Variation', NULL, 53, '2026-10-31 11:23:24', '2026-10-31 11:23:24'),
(55, 1, '1793446328_2137877092_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 54, '2026-10-31 11:32:08', '2026-10-31 11:32:08'),
(56, 1, '1793446475_58388592_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 55, '2026-10-31 11:34:35', '2026-10-31 11:34:35'),
(57, 1, '1793446622_1001546639_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 56, '2026-10-31 11:37:02', '2026-10-31 11:37:02'),
(58, 1, '1793446716_1772522240_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 57, '2026-10-31 11:38:36', '2026-10-31 11:38:36'),
(59, 1, '1793446837_1663349989_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 58, '2026-10-31 11:40:37', '2026-10-31 11:40:37'),
(60, 1, '1793446956_917897266_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 59, '2026-10-31 11:42:36', '2026-10-31 11:42:36'),
(61, 1, '1793447047_244575395_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 60, '2026-10-31 11:44:07', '2026-10-31 11:44:07'),
(62, 1, '1793447110_568219057_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 61, '2026-10-31 11:45:10', '2026-10-31 11:45:10'),
(63, 1, '1793447184_1938918690_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 62, '2026-10-31 11:46:24', '2026-10-31 11:46:24'),
(64, 1, '1793447376_1561411706_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 63, '2026-10-31 11:49:36', '2026-10-31 11:49:36'),
(65, 1, '1793447545_1602159032_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 64, '2026-10-31 11:52:25', '2026-10-31 11:52:25'),
(66, 1, '1793447698_427022_images (2).jpg', NULL, 1, 'App\\Variation', NULL, 65, '2026-10-31 11:54:58', '2026-10-31 11:54:58'),
(67, 1, '1793447879_832852581_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 66, '2026-10-31 11:57:59', '2026-10-31 11:57:59'),
(68, 1, '1793448010_198857788_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 67, '2026-10-31 12:00:10', '2026-10-31 12:00:10'),
(69, 1, '1793448254_1008220640_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 68, '2026-10-31 12:04:14', '2026-10-31 12:04:14'),
(70, 1, '1793448378_1559652756_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 69, '2026-10-31 12:06:18', '2026-10-31 12:06:18'),
(71, 1, '1793448480_2054240884_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 70, '2026-10-31 12:08:00', '2026-10-31 12:08:00'),
(72, 1, '1793448685_1258184716_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 71, '2026-10-31 12:11:25', '2026-10-31 12:11:25'),
(73, 1, '1793448835_967390400_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 72, '2026-10-31 12:13:55', '2026-10-31 12:13:55'),
(74, 1, '1793449003_1929981727_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 73, '2026-10-31 12:16:43', '2026-10-31 12:16:43'),
(75, 1, '1793449155_1584255378_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 74, '2026-10-31 12:19:15', '2026-10-31 12:19:15'),
(76, 1, '1793449274_1237509571_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 75, '2026-10-31 12:21:14', '2026-10-31 12:21:14'),
(77, 1, '1793449403_242803517_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 76, '2026-10-31 12:23:23', '2026-10-31 12:23:23'),
(78, 1, '1793449551_206031859_Weather care.jpg', NULL, 1, 'App\\Variation', NULL, 77, '2026-10-31 12:25:51', '2026-10-31 12:25:51'),
(79, 1, '1793500730_2121392521_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 78, '2026-11-01 02:38:50', '2026-11-01 02:38:50'),
(80, 1, '1793502340_457132725_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 79, '2026-11-01 03:05:40', '2026-11-01 03:05:40'),
(81, 1, '1793502482_579523092_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 80, '2026-11-01 03:08:02', '2026-11-01 03:08:02'),
(82, 1, '1793502568_1543057375_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 81, '2026-11-01 03:09:28', '2026-11-01 03:09:28'),
(83, 1, '1793502803_845387637_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 82, '2026-11-01 03:13:23', '2026-11-01 03:13:23'),
(84, 1, '1793502884_1469733223_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 83, '2026-11-01 03:14:44', '2026-11-01 03:14:44'),
(85, 1, '1793502981_1818763687_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 84, '2026-11-01 03:16:21', '2026-11-01 03:16:21'),
(86, 1, '1793503059_1796364541_synglo-super-gloss-enamel.webp', NULL, 1, 'App\\Variation', NULL, 85, '2026-11-01 03:17:39', '2026-11-01 03:17:39'),
(87, 1, '1793503420_477920409_formika Scraper.avif', NULL, 1, 'App\\Variation', NULL, 86, '2026-11-01 03:23:40', '2026-11-01 03:23:40'),
(88, 1, '1793503490_2036893549_formika Scraper.avif', NULL, 1, 'App\\Variation', NULL, 87, '2026-11-01 03:24:50', '2026-11-01 03:24:50'),
(89, 1, '1793503918_739016305_t6.jpg', NULL, 1, 'App\\Variation', NULL, 88, '2026-11-01 03:31:58', '2026-11-01 03:31:58'),
(90, 1, '1793504014_799538462_t6.jpg', NULL, 1, 'App\\Variation', NULL, 89, '2026-11-01 03:33:34', '2026-11-01 03:33:34'),
(91, 1, '1793504386_718308655_images (13).jpg', NULL, 1, 'App\\Variation', NULL, 90, '2026-11-01 03:39:46', '2026-11-01 03:39:46'),
(92, 1, '1793504525_939587967_images (13).jpg', NULL, 1, 'App\\Variation', NULL, 91, '2026-11-01 03:42:05', '2026-11-01 03:42:05'),
(93, 1, '1793505109_1246689655_s-l300.jpg', NULL, 1, 'App\\Variation', NULL, 92, '2026-11-01 03:51:49', '2026-11-01 03:51:49'),
(94, 1, '1793505475_175099787_4\'\' set roller.webp', NULL, 1, 'App\\Variation', NULL, 93, '2026-11-01 03:57:55', '2026-11-01 03:57:55'),
(95, 1, '1793505702_536621376_9\'\'f.png', NULL, 1, 'App\\Variation', NULL, 94, '2026-11-01 04:01:42', '2026-11-01 04:01:42'),
(96, 1, '1793505834_196392769_4\'\' roller.webp', NULL, 1, 'App\\Variation', NULL, 95, '2026-11-01 04:03:54', '2026-11-01 04:03:54'),
(97, 1, '1793505921_321626050_9\'\'set.webp', NULL, 1, 'App\\Variation', NULL, 96, '2026-11-01 04:05:21', '2026-11-01 04:05:21'),
(98, 1, '1793511666_1154856568_synglo.webp', NULL, 1, 'App\\Variation', NULL, 97, '2026-11-01 05:41:06', '2026-11-01 05:41:06'),
(99, 1, '1793511737_80084802_synglo.webp', NULL, 1, 'App\\Variation', NULL, 98, '2026-11-01 05:42:17', '2026-11-01 05:42:17'),
(100, 1, '1793511831_1373763546_synglo.webp', NULL, 1, 'App\\Variation', NULL, 99, '2026-11-01 05:43:51', '2026-11-01 05:43:51'),
(101, 1, '1793512080_142576558_synglo.webp', NULL, 1, 'App\\Variation', NULL, 100, '2026-11-01 05:48:00', '2026-11-01 05:48:00');

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE `migrations` (
  `id` int(10) UNSIGNED NOT NULL,
  `migration` varchar(191) NOT NULL,
  `batch` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `migrations`
--

INSERT INTO `migrations` (`id`, `migration`, `batch`) VALUES
(1, '2014_10_12_000000_create_users_table', 1),
(2, '2014_10_12_100000_create_password_resets_table', 1),
(3, '2016_06_01_000001_create_oauth_auth_codes_table', 1),
(4, '2016_06_01_000002_create_oauth_access_tokens_table', 1),
(5, '2016_06_01_000003_create_oauth_refresh_tokens_table', 1),
(6, '2016_06_01_000004_create_oauth_clients_table', 1),
(7, '2016_06_01_000005_create_oauth_personal_access_clients_table', 1),
(8, '2017_07_05_071953_create_currencies_table', 1),
(9, '2017_07_05_073658_create_business_table', 1),
(10, '2017_07_22_075923_add_business_id_users_table', 1),
(11, '2017_07_23_113209_create_brands_table', 1),
(12, '2017_07_26_083429_create_permission_tables', 1),
(13, '2017_07_26_110000_create_tax_rates_table', 1),
(14, '2017_07_26_122313_create_units_table', 1),
(15, '2017_07_27_075706_create_contacts_table', 1),
(16, '2017_08_04_071038_create_categories_table', 1),
(17, '2017_08_08_115903_create_products_table', 1),
(18, '2017_08_09_061616_create_variation_templates_table', 1),
(19, '2017_08_09_061638_create_variation_value_templates_table', 1),
(20, '2017_08_10_061146_create_product_variations_table', 1),
(21, '2017_08_10_061216_create_variations_table', 1),
(22, '2017_08_19_054827_create_transactions_table', 1),
(23, '2017_08_31_073533_create_purchase_lines_table', 1),
(24, '2017_10_15_064638_create_transaction_payments_table', 1),
(25, '2017_10_31_065621_add_default_sales_tax_to_business_table', 1),
(26, '2017_11_20_051930_create_table_group_sub_taxes', 1),
(27, '2017_11_20_063603_create_transaction_sell_lines', 1),
(28, '2017_11_21_064540_create_barcodes_table', 1),
(29, '2017_11_23_181237_create_invoice_schemes_table', 1),
(30, '2017_12_25_122822_create_business_locations_table', 1),
(31, '2017_12_25_160253_add_location_id_to_transactions_table', 1),
(32, '2017_12_25_163227_create_variation_location_details_table', 1),
(33, '2018_01_04_115627_create_sessions_table', 1),
(34, '2018_01_05_112817_create_invoice_layouts_table', 1),
(35, '2018_01_06_112303_add_invoice_scheme_id_and_invoice_layout_id_to_business_locations', 1),
(36, '2018_01_08_104124_create_expense_categories_table', 1),
(37, '2018_01_08_123327_modify_transactions_table_for_expenses', 1),
(38, '2018_01_09_111005_modify_payment_status_in_transactions_table', 1),
(39, '2018_01_09_111109_add_paid_on_column_to_transaction_payments_table', 1),
(40, '2018_01_25_172439_add_printer_related_fields_to_business_locations_table', 1),
(41, '2018_01_27_184322_create_printers_table', 1),
(42, '2018_01_30_181442_create_cash_registers_table', 1),
(43, '2018_01_31_125836_create_cash_register_transactions_table', 1),
(44, '2018_02_07_173326_modify_business_table', 1),
(45, '2018_02_08_105425_add_enable_product_expiry_column_to_business_table', 1),
(46, '2018_02_08_111027_add_expiry_period_and_expiry_period_type_columns_to_products_table', 1),
(47, '2018_02_08_131118_add_mfg_date_and_exp_date_purchase_lines_table', 1),
(48, '2018_02_08_155348_add_exchange_rate_to_transactions_table', 1),
(49, '2018_02_09_124945_modify_transaction_payments_table_for_contact_payments', 1),
(50, '2018_02_12_113640_create_transaction_sell_lines_purchase_lines_table', 1),
(51, '2018_02_12_114605_add_quantity_sold_in_purchase_lines_table', 1),
(52, '2018_02_13_183323_alter_decimal_fields_size', 1),
(53, '2018_02_14_161928_add_transaction_edit_days_to_business_table', 1),
(54, '2018_02_15_161032_add_document_column_to_transactions_table', 1),
(55, '2018_02_17_124709_add_more_options_to_invoice_layouts', 1),
(56, '2018_02_19_111517_add_keyboard_shortcut_column_to_business_table', 1),
(57, '2018_02_19_121537_stock_adjustment_move_to_transaction_table', 1),
(58, '2018_02_20_165505_add_is_direct_sale_column_to_transactions_table', 1),
(59, '2018_02_21_105329_create_system_table', 1),
(60, '2018_02_23_100549_version_1_2', 1),
(61, '2018_02_23_125648_add_enable_editing_sp_from_purchase_column_to_business_table', 1),
(62, '2018_02_26_103612_add_sales_commission_agent_column_to_business_table', 1),
(63, '2018_02_26_130519_modify_users_table_for_sales_cmmsn_agnt', 1),
(64, '2018_02_26_134500_add_commission_agent_to_transactions_table', 1),
(65, '2018_02_27_121422_add_item_addition_method_to_business_table', 1),
(66, '2018_02_27_170232_modify_transactions_table_for_stock_transfer', 1),
(67, '2018_03_05_153510_add_enable_inline_tax_column_to_business_table', 1),
(68, '2018_03_06_210206_modify_product_barcode_types', 1),
(69, '2018_03_13_181541_add_expiry_type_to_business_table', 1),
(70, '2018_03_16_113446_product_expiry_setting_for_business', 1),
(71, '2018_03_19_113601_add_business_settings_options', 1),
(72, '2018_03_26_125334_add_pos_settings_to_business_table', 1),
(73, '2018_03_26_165350_create_customer_groups_table', 1),
(74, '2018_03_27_122720_customer_group_related_changes_in_tables', 1),
(75, '2018_03_29_110138_change_tax_field_to_nullable_in_business_table', 1),
(76, '2018_03_29_115502_add_changes_for_sr_number_in_products_and_sale_lines_table', 1),
(77, '2018_03_29_134340_add_inline_discount_fields_in_purchase_lines', 1),
(78, '2018_03_31_140921_update_transactions_table_exchange_rate', 1),
(79, '2018_04_03_103037_add_contact_id_to_contacts_table', 1),
(80, '2018_04_03_122709_add_changes_to_invoice_layouts_table', 1),
(81, '2018_04_09_135320_change_exchage_rate_size_in_business_table', 1),
(82, '2018_04_17_123122_add_lot_number_to_business', 1),
(83, '2018_04_17_160845_add_product_racks_table', 1),
(84, '2018_04_20_182015_create_res_tables_table', 1),
(85, '2018_04_24_105246_restaurant_fields_in_transaction_table', 1),
(86, '2018_04_24_114149_add_enabled_modules_business_table', 1),
(87, '2018_04_24_133704_add_modules_fields_in_invoice_layout_table', 1),
(88, '2018_04_27_132653_quotation_related_change', 1),
(89, '2018_05_02_104439_add_date_format_and_time_format_to_business', 1),
(90, '2018_05_02_111939_add_sell_return_to_transaction_payments', 1),
(91, '2018_05_14_114027_add_rows_positions_for_products', 1),
(92, '2018_05_14_125223_add_weight_to_products_table', 1),
(93, '2018_05_14_164754_add_opening_stock_permission', 1),
(94, '2018_05_15_134729_add_design_to_invoice_layouts', 1),
(95, '2018_05_16_183307_add_tax_fields_invoice_layout', 1),
(96, '2018_05_18_191956_add_sell_return_to_transaction_table', 1),
(97, '2018_05_21_131349_add_custom_fileds_to_contacts_table', 1),
(98, '2018_05_21_131607_invoice_layout_fields_for_sell_return', 1),
(99, '2018_05_21_131949_add_custom_fileds_and_website_to_business_locations_table', 1),
(100, '2018_05_22_123527_create_reference_counts_table', 1),
(101, '2018_05_22_154540_add_ref_no_prefixes_column_to_business_table', 1),
(102, '2018_05_24_132620_add_ref_no_column_to_transaction_payments_table', 1),
(103, '2018_05_24_161026_add_location_id_column_to_business_location_table', 1),
(104, '2018_05_25_180603_create_modifiers_related_table', 1),
(105, '2018_05_29_121714_add_purchase_line_id_to_stock_adjustment_line_table', 1),
(106, '2018_05_31_114645_add_res_order_status_column_to_transactions_table', 1),
(107, '2018_06_05_103530_rename_purchase_line_id_in_stock_adjustment_lines_table', 1),
(108, '2018_06_05_111905_modify_products_table_for_modifiers', 1),
(109, '2018_06_06_110524_add_parent_sell_line_id_column_to_transaction_sell_lines_table', 1),
(110, '2018_06_07_152443_add_is_service_staff_to_roles_table', 1),
(111, '2018_06_07_182258_add_image_field_to_products_table', 1),
(112, '2018_06_13_133705_create_bookings_table', 1),
(113, '2018_06_15_173636_add_email_column_to_contacts_table', 1),
(114, '2018_06_27_182835_add_superadmin_related_fields_business', 1),
(115, '2018_06_27_185405_create_packages_table', 1),
(116, '2018_06_28_182803_create_subscriptions_table', 1),
(117, '2018_07_10_101913_add_custom_fields_to_products_table', 1),
(118, '2018_07_17_103434_add_sales_person_name_label_to_invoice_layouts_table', 1),
(119, '2018_07_17_163920_add_theme_skin_color_column_to_business_table', 1),
(120, '2018_07_17_182021_add_rows_to_system_table', 1),
(121, '2018_07_19_131721_add_options_to_packages_table', 1),
(122, '2018_07_24_160319_add_lot_no_line_id_to_transaction_sell_lines_table', 1),
(123, '2018_07_25_110004_add_show_expiry_and_show_lot_colums_to_invoice_layouts_table', 1),
(124, '2018_07_25_172004_add_discount_columns_to_transaction_sell_lines_table', 1),
(125, '2018_07_26_124720_change_design_column_type_in_invoice_layouts_table', 1),
(126, '2018_07_26_170424_add_unit_price_before_discount_column_to_transaction_sell_line_table', 1),
(127, '2018_07_28_103614_add_credit_limit_column_to_contacts_table', 1),
(128, '2018_08_08_110755_add_new_payment_methods_to_transaction_payments_table', 1),
(129, '2018_08_08_122225_modify_cash_register_transactions_table_for_new_payment_methods', 1),
(130, '2018_08_14_104036_add_opening_balance_type_to_transactions_table', 1),
(131, '2018_08_17_155534_add_min_termination_alert_days', 1),
(132, '2018_08_28_105945_add_business_based_username_settings_to_system_table', 1),
(133, '2018_08_30_105906_add_superadmin_communicator_logs_table', 1),
(134, '2018_09_04_155900_create_accounts_table', 1),
(135, '2018_09_06_114438_create_selling_price_groups_table', 1),
(136, '2018_09_06_154057_create_variation_group_prices_table', 1),
(137, '2018_09_07_102413_add_permission_to_access_default_selling_price', 1),
(138, '2018_09_07_134858_add_selling_price_group_id_to_transactions_table', 1),
(139, '2018_09_10_112448_update_product_type_to_single_if_null_in_products_table', 1),
(140, '2018_09_10_152703_create_account_transactions_table', 1),
(141, '2018_09_10_173656_add_account_id_column_to_transaction_payments_table', 1),
(142, '2018_09_19_123914_create_notification_templates_table', 1),
(143, '2018_09_22_110504_add_sms_and_email_settings_columns_to_business_table', 1),
(144, '2018_09_24_134942_add_lot_no_line_id_to_stock_adjustment_lines_table', 1),
(145, '2018_09_26_105557_add_transaction_payments_for_existing_expenses', 1),
(146, '2018_09_27_111609_modify_transactions_table_for_purchase_return', 1),
(147, '2018_09_27_131154_add_quantity_returned_column_to_purchase_lines_table', 1),
(148, '2018_10_02_131401_add_return_quantity_column_to_transaction_sell_lines_table', 1),
(149, '2018_10_03_104918_add_qty_returned_column_to_transaction_sell_lines_purchase_lines_table', 1),
(150, '2018_10_03_185947_add_default_notification_templates_to_database', 1),
(151, '2018_10_09_153105_add_business_id_to_transaction_payments_table', 1),
(152, '2018_10_16_135229_create_permission_for_sells_and_purchase', 1),
(153, '2018_10_22_114441_add_columns_for_variable_product_modifications', 1),
(154, '2018_10_22_134428_modify_variable_product_data', 1),
(155, '2018_10_30_181558_add_table_tax_headings_to_invoice_layout', 1),
(156, '2018_10_31_122619_add_pay_terms_field_transactions_table', 1),
(157, '2018_10_31_161328_add_new_permissions_for_pos_screen', 1),
(158, '2018_10_31_174752_add_access_selected_contacts_only_to_users_table', 1),
(159, '2018_10_31_175627_add_user_contact_access', 1),
(160, '2018_10_31_180559_add_auto_send_sms_column_to_notification_templates_table', 1),
(161, '2018_11_02_130636_add_custom_permissions_to_packages_table', 1),
(162, '2018_11_02_171949_change_card_type_column_to_varchar_in_transaction_payments_table', 1),
(163, '2018_11_05_161848_add_more_fields_to_packages_table', 1),
(164, '2018_11_08_105621_add_role_permissions', 1),
(165, '2018_11_26_114135_add_is_suspend_column_to_transactions_table', 1),
(166, '2018_11_28_104410_modify_units_table_for_multi_unit', 1),
(167, '2018_11_28_170952_add_sub_unit_id_to_purchase_lines_and_sell_lines', 1),
(168, '2018_11_29_115918_add_primary_key_in_system_table', 1),
(169, '2018_12_03_185546_add_product_description_column_to_products_table', 1),
(170, '2018_12_06_114937_modify_system_table_and_users_table', 1),
(171, '2018_12_10_124621_modify_system_table_values_null_default', 1),
(172, '2018_12_13_160007_add_custom_fields_display_options_to_invoice_layouts_table', 1),
(173, '2018_12_14_103307_modify_system_table', 1),
(174, '2018_12_18_133837_add_prev_balance_due_columns_to_invoice_layouts_table', 1),
(175, '2018_12_18_170656_add_invoice_token_column_to_transaction_table', 1),
(176, '2018_12_20_133639_add_date_time_format_column_to_invoice_layouts_table', 1),
(177, '2018_12_21_120659_add_recurring_invoice_fields_to_transactions_table', 1),
(178, '2018_12_24_154933_create_notifications_table', 1),
(179, '2019_01_08_112015_add_document_column_to_transaction_payments_table', 1),
(180, '2019_01_10_124645_add_account_permission', 1),
(181, '2019_01_16_125825_add_subscription_no_column_to_transactions_table', 1),
(182, '2019_01_28_111647_add_order_addresses_column_to_transactions_table', 1),
(183, '2019_02_13_173821_add_is_inactive_column_to_products_table', 1),
(184, '2019_02_19_103118_create_discounts_table', 1),
(185, '2019_02_21_120324_add_discount_id_column_to_transaction_sell_lines_table', 1),
(186, '2019_02_21_134324_add_permission_for_discount', 1),
(187, '2019_03_04_170832_add_service_staff_columns_to_transaction_sell_lines_table', 1),
(188, '2019_03_09_102425_add_sub_type_column_to_transactions_table', 1),
(189, '2019_03_09_124457_add_indexing_transaction_sell_lines_purchase_lines_table', 1),
(190, '2019_03_12_120336_create_activity_log_table', 1),
(191, '2019_03_15_132925_create_media_table', 1),
(192, '2019_05_08_130339_add_indexing_to_parent_id_in_transaction_payments_table', 1),
(193, '2019_05_10_132311_add_missing_column_indexing', 1),
(194, '2019_05_10_135434_add_missing_database_column_indexes', 1),
(195, '2019_05_14_091812_add_show_image_column_to_invoice_layouts_table', 1),
(196, '2019_05_25_104922_add_view_purchase_price_permission', 1),
(197, '2019_06_17_103515_add_profile_informations_columns_to_users_table', 1),
(198, '2019_06_18_135524_add_permission_to_view_own_sales_only', 1),
(199, '2019_06_19_112058_add_database_changes_for_reward_points', 1),
(200, '2019_06_28_133732_change_type_column_to_string_in_transactions_table', 1),
(201, '2019_07_13_111420_add_is_created_from_api_column_to_transactions_table', 1),
(202, '2019_07_15_165136_add_fields_for_combo_product', 1),
(203, '2019_07_19_103446_add_mfg_quantity_used_column_to_purchase_lines_table', 1),
(204, '2019_07_22_152649_add_not_for_selling_in_product_table', 1),
(205, '2019_07_29_185351_add_show_reward_point_column_to_invoice_layouts_table', 1),
(206, '2019_08_08_162302_add_sub_units_related_fields', 1),
(207, '2019_08_16_115300_create_superadmin_frontend_pages_table', 1),
(208, '2019_08_26_133419_update_price_fields_decimal_point', 1),
(209, '2019_09_02_160054_remove_location_permissions_from_roles', 1),
(210, '2019_09_03_185259_add_permission_for_pos_screen', 1),
(211, '2019_09_04_163141_add_location_id_to_cash_registers_table', 1),
(212, '2019_09_04_184008_create_types_of_services_table', 1),
(213, '2019_09_06_131445_add_types_of_service_fields_to_transactions_table', 1),
(214, '2019_09_09_134810_add_default_selling_price_group_id_column_to_business_locations_table', 1),
(215, '2019_09_12_105616_create_product_locations_table', 1),
(216, '2019_09_17_122522_add_custom_labels_column_to_business_table', 1),
(217, '2019_09_18_164319_add_shipping_fields_to_transactions_table', 1),
(218, '2019_09_19_170927_close_all_active_registers', 1),
(219, '2019_09_23_161906_add_media_description_cloumn_to_media_table', 1),
(220, '2019_10_18_155633_create_account_types_table', 1),
(221, '2019_10_22_163335_add_common_settings_column_to_business_table', 1),
(222, '2019_10_29_132521_add_update_purchase_status_permission', 1),
(223, '2019_11_09_110522_add_indexing_to_lot_number', 1),
(224, '2019_11_19_170824_add_is_active_column_to_business_locations_table', 1),
(225, '2019_11_21_162913_change_quantity_field_types_to_decimal', 1),
(226, '2019_11_25_160340_modify_categories_table_for_polymerphic_relationship', 1),
(227, '2019_12_02_105025_create_warranties_table', 1),
(228, '2019_12_03_180342_add_common_settings_field_to_invoice_layouts_table', 1),
(229, '2019_12_05_183955_add_more_fields_to_users_table', 1),
(230, '2019_12_06_174904_add_change_return_label_column_to_invoice_layouts_table', 1),
(231, '2019_12_11_121307_add_draft_and_quotation_list_permissions', 1),
(232, '2019_12_12_180126_copy_expense_total_to_total_before_tax', 1),
(233, '2019_12_19_181412_make_alert_quantity_field_nullable_on_products_table', 1),
(234, '2019_12_25_173413_create_dashboard_configurations_table', 1),
(235, '2020_01_08_133506_create_document_and_notes_table', 1),
(236, '2020_01_09_113252_add_cc_bcc_column_to_notification_templates_table', 1),
(237, '2020_01_16_174818_add_round_off_amount_field_to_transactions_table', 1),
(238, '2020_01_28_162345_add_weighing_scale_settings_in_business_settings_table', 1),
(239, '2020_02_18_172447_add_import_fields_to_transactions_table', 1),
(240, '2020_03_13_135844_add_is_active_column_to_selling_price_groups_table', 1),
(241, '2020_03_16_115449_add_contact_status_field_to_contacts_table', 1),
(242, '2020_03_26_124736_add_allow_login_column_in_users_table', 1),
(243, '2020_04_13_154150_add_feature_products_column_to_business_loactions', 1),
(244, '2020_04_15_151802_add_user_type_to_users_table', 1),
(245, '2020_04_22_153905_add_subscription_repeat_on_column_to_transactions_table', 1),
(246, '2020_04_28_111436_add_shipping_address_to_contacts_table', 1),
(247, '2020_06_01_094654_add_max_sale_discount_column_to_users_table', 1),
(248, '2020_06_12_162245_modify_contacts_table', 1),
(249, '2020_06_22_103104_change_recur_interval_default_to_one', 1),
(250, '2020_07_09_174621_add_balance_field_to_contacts_table', 1),
(251, '2020_07_23_104933_change_status_column_to_varchar_in_transaction_table', 1),
(252, '2020_09_07_171059_change_completed_stock_transfer_status_to_final', 1),
(253, '2020_09_21_123224_modify_booking_status_column_in_bookings_table', 1),
(254, '2020_09_22_121639_create_discount_variations_table', 1),
(255, '2020_10_05_121550_modify_business_location_table_for_invoice_layout', 1),
(256, '2020_10_16_175726_set_status_as_received_for_opening_stock', 1),
(257, '2020_10_23_170823_add_for_group_tax_column_to_tax_rates_table', 1),
(258, '2020_11_04_130940_add_more_custom_fields_to_contacts_table', 1),
(259, '2020_11_10_152841_add_cash_register_permissions', 1),
(260, '2020_11_17_164041_modify_type_column_to_varchar_in_contacts_table', 1),
(261, '2020_12_18_181447_add_shipping_custom_fields_to_transactions_table', 1),
(262, '2020_12_22_164303_add_sub_status_column_to_transactions_table', 1),
(263, '2020_12_24_153050_add_custom_fields_to_transactions_table', 1),
(264, '2020_12_28_105403_add_whatsapp_text_column_to_notification_templates_table', 1),
(265, '2020_12_29_165925_add_model_document_type_to_media_table', 1),
(266, '2021_02_08_175632_add_contact_number_fields_to_users_table', 1),
(267, '2021_02_11_172217_add_indexing_for_multiple_columns', 1),
(268, '2021_02_23_122043_add_more_columns_to_customer_groups_table', 1),
(269, '2021_02_24_175551_add_print_invoice_permission_to_all_roles', 1),
(270, '2021_03_03_162021_add_purchase_order_columns_to_purchase_lines_and_transactions_table', 1),
(271, '2021_03_11_120229_add_sales_order_columns', 1),
(272, '2021_03_16_120705_add_business_id_to_activity_log_table', 1),
(273, '2021_03_16_153427_add_code_columns_to_business_table', 1),
(274, '2021_03_18_173308_add_account_details_column_to_accounts_table', 1),
(275, '2021_03_18_183119_add_prefer_payment_account_columns_to_transactions_table', 1),
(276, '2021_03_22_120810_add_more_types_of_service_custom_fields', 1),
(277, '2021_03_24_183132_add_shipping_export_custom_field_details_to_contacts_table', 1),
(278, '2021_03_25_170715_add_export_custom_fields_info_to_transactions_table', 1),
(279, '2021_04_15_063449_add_denominations_column_to_cash_registers_table', 1),
(280, '2021_05_22_083426_add_indexing_to_account_transactions_table', 1),
(281, '2021_07_08_065808_add_additional_expense_columns_to_transaction_table', 1),
(282, '2021_07_13_082918_add_qr_code_columns_to_invoice_layouts_table', 1),
(283, '2021_07_21_061615_add_fields_to_show_commission_agent_in_invoice_layout', 1),
(284, '2021_08_13_105549_add_crm_contact_id_to_users_table', 1),
(285, '2021_08_25_114932_add_payment_link_fields_to_transaction_payments_table', 1),
(286, '2021_09_01_063110_add_spg_column_to_discounts_table', 1),
(287, '2021_09_03_061528_modify_cash_register_transactions_table', 1),
(288, '2021_10_05_061658_add_source_column_to_transactions_table', 1),
(289, '2021_12_16_121851_add_parent_id_column_to_expense_categories_table', 1),
(290, '2022_04_14_075120_add_payment_type_column_to_transaction_payments_table', 1),
(291, '2022_04_21_083327_create_cash_denominations_table', 1),
(292, '2022_05_10_055307_add_delivery_date_column_to_transactions_table', 1),
(293, '2022_06_13_123135_add_currency_precision_and_quantity_precision_fields_to_business_table', 1),
(294, '2022_06_28_133342_add_secondary_unit_columns_to_products_sell_line_purchase_lines_tables', 1),
(295, '2022_07_13_114307_create_purchase_requisition_related_columns', 1),
(296, '2022_08_25_132707_add_service_staff_timer_fields_to_products_and_users_table', 1),
(297, '2023_01_28_114255_add_letter_head_column_to_invoice_layouts_table', 1),
(298, '2023_02_11_161510_add_event_column_to_activity_log_table', 1),
(299, '2023_02_11_161511_add_batch_uuid_column_to_activity_log_table', 1),
(300, '2023_03_02_170312_add_provider_to_oauth_clients_table', 1),
(301, '2023_03_21_122731_add_sale_invoice_scheme_id_business_table', 1),
(302, '2023_03_21_170446_add_number_type_to_invoice_scheme', 1),
(303, '2023_04_17_155216_add_custom_fields_to_products', 1),
(304, '2023_04_28_130247_add_price_type_to_group_price_table', 1),
(305, '2023_06_10_132121_create_coupons_table', 1),
(306, '2023_06_16_141928_add_column_in_subscriptions', 1),
(307, '2023_06_21_033923_add_delivery_person_in_transactions', 1),
(308, '2023_06_29_183442_add_mark_package_as_popular', 1),
(309, '2023_07_04_151432_add_column_business', 1),
(310, '2023_07_13_191306_add_businesses_column_in_coupons', 1),
(311, '2023_09_13_153555_add_service_staff_pin_columns_in_users', 1),
(312, '2023_09_15_154404_add_is_kitchen_order_in_transactions', 1),
(313, '2023_12_06_152840_add_contact_type_in_contacts', 1),
(314, '2024_10_03_151459_modify_transaction_sell_lines_purchase_lines_table', 1),
(315, '2025_03_07_114637_add_more_addresh_column_in_contact', 1),
(316, '2025_09_19_120000_add_previous_balance_due_fields_to_invoice_layouts_table', 1),
(317, '2026_04_03_000001_add_transaction_payment_id_to_cash_register_transactions', 1),
(318, '2026_04_14_000001_add_tunisian_dinar_currency', 1),
(319, '2026_10_29_023500_add_sku_index_to_products_table', 1),
(320, '2026_12_14_000001_create_offline_sync_records_table', 2);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_permissions`
--

CREATE TABLE `model_has_permissions` (
  `permission_id` int(10) UNSIGNED NOT NULL,
  `model_type` varchar(191) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_permissions`
--

INSERT INTO `model_has_permissions` (`permission_id`, `model_type`, `model_id`) VALUES
(80, 'App\\User', 2);

-- --------------------------------------------------------

--
-- Table structure for table `model_has_roles`
--

CREATE TABLE `model_has_roles` (
  `role_id` int(10) UNSIGNED NOT NULL,
  `model_type` varchar(191) NOT NULL,
  `model_id` bigint(20) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `model_has_roles`
--

INSERT INTO `model_has_roles` (`role_id`, `model_type`, `model_id`) VALUES
(1, 'App\\User', 1),
(1, 'App\\User', 2);

-- --------------------------------------------------------

--
-- Table structure for table `notifications`
--

CREATE TABLE `notifications` (
  `id` char(36) NOT NULL,
  `type` varchar(191) NOT NULL,
  `notifiable_type` varchar(191) NOT NULL,
  `notifiable_id` bigint(20) UNSIGNED NOT NULL,
  `data` text NOT NULL,
  `read_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `notification_templates`
--

CREATE TABLE `notification_templates` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(11) NOT NULL,
  `template_for` varchar(191) NOT NULL,
  `email_body` text DEFAULT NULL,
  `sms_body` text DEFAULT NULL,
  `whatsapp_text` text DEFAULT NULL,
  `subject` varchar(191) DEFAULT NULL,
  `cc` varchar(191) DEFAULT NULL,
  `bcc` varchar(191) DEFAULT NULL,
  `auto_send` tinyint(1) NOT NULL DEFAULT 0,
  `auto_send_sms` tinyint(1) NOT NULL DEFAULT 0,
  `auto_send_wa_notif` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `notification_templates`
--

INSERT INTO `notification_templates` (`id`, `business_id`, `template_for`, `email_body`, `sms_body`, `whatsapp_text`, `subject`, `cc`, `bcc`, `auto_send`, `auto_send_sms`, `auto_send_wa_notif`, `created_at`, `updated_at`) VALUES
(1, 1, 'new_sale', '<p>Dear {contact_name},</p>\n\n                    <p>Your invoice number is {invoice_number}<br />\n                    Total amount: {total_amount}<br />\n                    Paid amount: {received_amount}</p>\n\n                    <p>Thank you for shopping with us.</p>\n\n                    <p>{business_logo}</p>\n\n                    <p>&nbsp;</p>', 'Dear {contact_name}, Thank you for shopping with us. {business_name}', NULL, 'Thank you from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(2, 1, 'payment_received', '<p>Dear {contact_name},</p>\n\n                <p>We have received a payment of {received_amount}</p>\n\n                <p>{business_logo}</p>', 'Dear {contact_name}, We have received a payment of {received_amount}. {business_name}', NULL, 'Payment Received, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(3, 1, 'payment_reminder', '<p>Dear {contact_name},</p>\n\n                    <p>This is to remind you that you have pending payment of {due_amount}. Kindly pay it as soon as possible.</p>\n\n                    <p>{business_logo}</p>', 'Dear {contact_name}, You have pending payment of {due_amount}. Kindly pay it as soon as possible. {business_name}', NULL, 'Payment Reminder, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(4, 1, 'new_booking', '<p>Dear {contact_name},</p>\n\n                    <p>Your booking is confirmed</p>\n\n                    <p>Date: {start_time} to {end_time}</p>\n\n                    <p>Table: {table}</p>\n\n                    <p>Location: {location}</p>\n\n                    <p>{business_logo}</p>', 'Dear {contact_name}, Your booking is confirmed. Date: {start_time} to {end_time}, Table: {table}, Location: {location}', NULL, 'Booking Confirmed - {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(5, 1, 'new_order', '<p>Dear {contact_name},</p>\n\n                    <p>We have a new order with reference number {order_ref_number}. Kindly process the products as soon as possible.</p>\n\n                    <p>{business_name}<br />\n                    {business_logo}</p>', 'Dear {contact_name}, We have a new order with reference number {order_ref_number}. Kindly process the products as soon as possible. {business_name}', NULL, 'New Order, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(6, 1, 'payment_paid', '<p>Dear {contact_name},</p>\n\n                    <p>We have paid amount {paid_amount} again invoice number {order_ref_number}.<br />\n                    Kindly note it down.</p>\n\n                    <p>{business_name}<br />\n                    {business_logo}</p>', 'We have paid amount {paid_amount} again invoice number {order_ref_number}.\n                    Kindly note it down. {business_name}', NULL, 'Payment Paid, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(7, 1, 'items_received', '<p>Dear {contact_name},</p>\n\n                    <p>We have received all items from invoice reference number {order_ref_number}. Thank you for processing it.</p>\n\n                    <p>{business_name}<br />\n                    {business_logo}</p>', 'We have received all items from invoice reference number {order_ref_number}. Thank you for processing it. {business_name}', NULL, 'Items received, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(8, 1, 'items_pending', '<p>Dear {contact_name},<br />\n                    This is to remind you that we have not yet received some items from invoice reference number {order_ref_number}. Please process it as soon as possible.</p>\n\n                    <p>{business_name}<br />\n                    {business_logo}</p>', 'This is to remind you that we have not yet received some items from invoice reference number {order_ref_number} . Please process it as soon as possible.{business_name}', NULL, 'Items Pending, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(9, 1, 'new_quotation', '<p>Dear {contact_name},</p>\n\n                    <p>Your quotation number is {invoice_number}<br />\n                    Total amount: {total_amount}</p>\n\n                    <p>Thank you for shopping with us.</p>\n\n                    <p>{business_logo}</p>\n\n                    <p>&nbsp;</p>', 'Dear {contact_name}, Thank you for shopping with us. {business_name}', NULL, 'Thank you from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(10, 1, 'purchase_order', '<p>Dear {contact_name},</p>\n\n                    <p>We have a new purchase order with reference number {order_ref_number}. The respective invoice is attached here with.</p>\n\n                    <p>{business_logo}</p>', 'We have a new purchase order with reference number {order_ref_number}. {business_name}', NULL, 'New Purchase Order, from {business_name}', NULL, NULL, 0, 0, 0, '2026-10-29 19:22:21', '2026-10-29 19:22:21');

-- --------------------------------------------------------

--
-- Table structure for table `oauth_access_tokens`
--

CREATE TABLE `oauth_access_tokens` (
  `id` varchar(100) NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  `client_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) DEFAULT NULL,
  `scopes` text DEFAULT NULL,
  `revoked` tinyint(1) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `expires_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `oauth_auth_codes`
--

CREATE TABLE `oauth_auth_codes` (
  `id` varchar(100) NOT NULL,
  `user_id` bigint(20) NOT NULL,
  `client_id` int(10) UNSIGNED NOT NULL,
  `scopes` text DEFAULT NULL,
  `revoked` tinyint(1) NOT NULL,
  `expires_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `oauth_clients`
--

CREATE TABLE `oauth_clients` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` bigint(20) DEFAULT NULL,
  `name` varchar(191) NOT NULL,
  `secret` varchar(100) NOT NULL,
  `provider` varchar(191) DEFAULT NULL,
  `redirect` text NOT NULL,
  `personal_access_client` tinyint(1) NOT NULL,
  `password_client` tinyint(1) NOT NULL,
  `revoked` tinyint(1) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `oauth_personal_access_clients`
--

CREATE TABLE `oauth_personal_access_clients` (
  `id` int(10) UNSIGNED NOT NULL,
  `client_id` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `oauth_refresh_tokens`
--

CREATE TABLE `oauth_refresh_tokens` (
  `id` varchar(100) NOT NULL,
  `access_token_id` varchar(100) NOT NULL,
  `revoked` tinyint(1) NOT NULL,
  `expires_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `offline_sync_records`
--

CREATE TABLE `offline_sync_records` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `client_uuid` char(36) NOT NULL,
  `business_id` int(10) UNSIGNED DEFAULT NULL,
  `location_id` int(10) UNSIGNED DEFAULT NULL,
  `transaction_id` bigint(20) UNSIGNED DEFAULT NULL,
  `status` varchar(20) NOT NULL DEFAULT 'syncing',
  `payload` longtext DEFAULT NULL,
  `response` longtext DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `packages`
--

CREATE TABLE `packages` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` text NOT NULL,
  `location_count` int(11) NOT NULL COMMENT 'No. of Business Locations, 0 = infinite option.',
  `user_count` int(11) NOT NULL,
  `product_count` int(11) NOT NULL,
  `bookings` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Enable/Disable bookings',
  `kitchen` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Enable/Disable kitchen',
  `order_screen` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Enable/Disable order_screen',
  `tables` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Enable/Disable tables',
  `invoice_count` int(11) NOT NULL,
  `interval` enum('days','months','years') NOT NULL,
  `interval_count` int(11) NOT NULL,
  `trial_days` int(11) NOT NULL,
  `price` decimal(22,4) NOT NULL,
  `custom_permissions` longtext NOT NULL,
  `created_by` int(11) NOT NULL,
  `sort_order` int(11) NOT NULL DEFAULT 0,
  `is_active` tinyint(1) NOT NULL,
  `mark_package_as_popular` tinyint(1) NOT NULL,
  `businesses` longtext DEFAULT NULL,
  `is_private` tinyint(1) NOT NULL DEFAULT 0,
  `is_one_time` tinyint(1) NOT NULL DEFAULT 0,
  `enable_custom_link` tinyint(1) NOT NULL DEFAULT 0,
  `custom_link` varchar(191) DEFAULT NULL,
  `custom_link_text` varchar(191) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `packages`
--

INSERT INTO `packages` (`id`, `name`, `description`, `location_count`, `user_count`, `product_count`, `bookings`, `kitchen`, `order_screen`, `tables`, `invoice_count`, `interval`, `interval_count`, `trial_days`, `price`, `custom_permissions`, `created_by`, `sort_order`, `is_active`, `mark_package_as_popular`, `businesses`, `is_private`, `is_one_time`, `enable_custom_link`, `custom_link`, `custom_link_text`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 'Default', 'Outlet 1', 1, 0, 0, 0, 0, 0, 0, 0, 'days', 365, 0, 2500.0000, '', 1, 1, 1, 0, NULL, 1, 0, 0, '', '', NULL, '2026-10-29 19:26:35', '2026-10-29 19:26:35');

-- --------------------------------------------------------

--
-- Table structure for table `password_resets`
--

CREATE TABLE `password_resets` (
  `email` varchar(191) NOT NULL,
  `token` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `permissions`
--

CREATE TABLE `permissions` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `guard_name` varchar(191) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `permissions`
--

INSERT INTO `permissions` (`id`, `name`, `guard_name`, `created_at`, `updated_at`) VALUES
(1, 'profit_loss_report.view', 'web', '2026-10-29 19:17:30', NULL),
(2, 'direct_sell.access', 'web', '2026-10-29 19:17:30', NULL),
(3, 'product.opening_stock', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(4, 'crud_all_bookings', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(5, 'crud_own_bookings', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(6, 'access_default_selling_price', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(7, 'purchase.payments', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(8, 'sell.payments', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(9, 'edit_product_price_from_sale_screen', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(10, 'edit_product_discount_from_sale_screen', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(11, 'roles.view', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(12, 'roles.create', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(13, 'roles.update', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(14, 'roles.delete', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(15, 'account.access', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(16, 'discount.access', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(17, 'view_purchase_price', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(18, 'view_own_sell_only', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(19, 'edit_product_discount_from_pos_screen', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(20, 'edit_product_price_from_pos_screen', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(21, 'access_shipping', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(22, 'purchase.update_status', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(23, 'list_drafts', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(24, 'list_quotations', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(25, 'view_cash_register', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(26, 'close_cash_register', 'web', '2026-10-29 19:17:31', '2026-10-29 19:17:31'),
(27, 'print_invoice', 'web', '2026-10-29 19:17:32', '2026-10-29 19:17:32'),
(28, 'user.view', 'web', '2026-10-29 19:17:32', NULL),
(29, 'user.create', 'web', '2026-10-29 19:17:32', NULL),
(30, 'user.update', 'web', '2026-10-29 19:17:32', NULL),
(31, 'user.delete', 'web', '2026-10-29 19:17:32', NULL),
(32, 'supplier.view', 'web', '2026-10-29 19:17:32', NULL),
(33, 'supplier.create', 'web', '2026-10-29 19:17:32', NULL),
(34, 'supplier.update', 'web', '2026-10-29 19:17:32', NULL),
(35, 'supplier.delete', 'web', '2026-10-29 19:17:32', NULL),
(36, 'customer.view', 'web', '2026-10-29 19:17:32', NULL),
(37, 'customer.create', 'web', '2026-10-29 19:17:32', NULL),
(38, 'customer.update', 'web', '2026-10-29 19:17:32', NULL),
(39, 'customer.delete', 'web', '2026-10-29 19:17:32', NULL),
(40, 'product.view', 'web', '2026-10-29 19:17:32', NULL),
(41, 'product.create', 'web', '2026-10-29 19:17:32', NULL),
(42, 'product.update', 'web', '2026-10-29 19:17:32', NULL),
(43, 'product.delete', 'web', '2026-10-29 19:17:32', NULL),
(44, 'purchase.view', 'web', '2026-10-29 19:17:32', NULL),
(45, 'purchase.create', 'web', '2026-10-29 19:17:32', NULL),
(46, 'purchase.update', 'web', '2026-10-29 19:17:32', NULL),
(47, 'purchase.delete', 'web', '2026-10-29 19:17:32', NULL),
(48, 'sell.view', 'web', '2026-10-29 19:17:32', NULL),
(49, 'sell.create', 'web', '2026-10-29 19:17:32', NULL),
(50, 'sell.update', 'web', '2026-10-29 19:17:32', NULL),
(51, 'sell.delete', 'web', '2026-10-29 19:17:32', NULL),
(52, 'purchase_n_sell_report.view', 'web', '2026-10-29 19:17:32', NULL),
(53, 'contacts_report.view', 'web', '2026-10-29 19:17:32', NULL),
(54, 'stock_report.view', 'web', '2026-10-29 19:17:32', NULL),
(55, 'tax_report.view', 'web', '2026-10-29 19:17:32', NULL),
(56, 'trending_product_report.view', 'web', '2026-10-29 19:17:32', NULL),
(57, 'register_report.view', 'web', '2026-10-29 19:17:32', NULL),
(58, 'sales_representative.view', 'web', '2026-10-29 19:17:32', NULL),
(59, 'expense_report.view', 'web', '2026-10-29 19:17:32', NULL),
(60, 'business_settings.access', 'web', '2026-10-29 19:17:32', NULL),
(61, 'barcode_settings.access', 'web', '2026-10-29 19:17:32', NULL),
(62, 'invoice_settings.access', 'web', '2026-10-29 19:17:32', NULL),
(63, 'brand.view', 'web', '2026-10-29 19:17:32', NULL),
(64, 'brand.create', 'web', '2026-10-29 19:17:32', NULL),
(65, 'brand.update', 'web', '2026-10-29 19:17:32', NULL),
(66, 'brand.delete', 'web', '2026-10-29 19:17:32', NULL),
(67, 'tax_rate.view', 'web', '2026-10-29 19:17:32', NULL),
(68, 'tax_rate.create', 'web', '2026-10-29 19:17:32', NULL),
(69, 'tax_rate.update', 'web', '2026-10-29 19:17:32', NULL),
(70, 'tax_rate.delete', 'web', '2026-10-29 19:17:32', NULL),
(71, 'unit.view', 'web', '2026-10-29 19:17:32', NULL),
(72, 'unit.create', 'web', '2026-10-29 19:17:32', NULL),
(73, 'unit.update', 'web', '2026-10-29 19:17:32', NULL),
(74, 'unit.delete', 'web', '2026-10-29 19:17:32', NULL),
(75, 'category.view', 'web', '2026-10-29 19:17:32', NULL),
(76, 'category.create', 'web', '2026-10-29 19:17:32', NULL),
(77, 'category.update', 'web', '2026-10-29 19:17:32', NULL),
(78, 'category.delete', 'web', '2026-10-29 19:17:32', NULL),
(79, 'expense.access', 'web', '2026-10-29 19:17:32', NULL),
(80, 'access_all_locations', 'web', '2026-10-29 19:17:32', NULL),
(81, 'dashboard.data', 'web', '2026-10-29 19:17:32', NULL),
(82, 'location.1', 'web', '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(83, 'selling_price_group.1', 'web', '2026-10-30 12:14:09', '2026-10-30 12:14:09');

-- --------------------------------------------------------

--
-- Table structure for table `printers`
--

CREATE TABLE `printers` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `connection_type` enum('network','windows','linux') NOT NULL,
  `capability_profile` enum('default','simple','SP2000','TEP-200M','P822D') NOT NULL DEFAULT 'default',
  `char_per_line` varchar(191) DEFAULT NULL,
  `ip_address` varchar(191) DEFAULT NULL,
  `port` varchar(191) DEFAULT NULL,
  `path` varchar(191) DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `printers`
--

INSERT INTO `printers` (`id`, `business_id`, `name`, `connection_type`, `capability_profile`, `char_per_line`, `ip_address`, `port`, `path`, `created_by`, `created_at`, `updated_at`) VALUES
(1, 1, 'Xprinter80', 'windows', 'default', '42', '', '', 'Documents', 1, '2026-10-30 12:43:10', '2026-10-30 12:43:10');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `type` enum('single','variable','modifier','combo') DEFAULT NULL,
  `unit_id` int(11) UNSIGNED DEFAULT NULL,
  `secondary_unit_id` int(11) DEFAULT NULL,
  `sub_unit_ids` text DEFAULT NULL,
  `brand_id` int(10) UNSIGNED DEFAULT NULL,
  `category_id` int(10) UNSIGNED DEFAULT NULL,
  `sub_category_id` int(10) UNSIGNED DEFAULT NULL,
  `tax` int(10) UNSIGNED DEFAULT NULL,
  `tax_type` enum('inclusive','exclusive') NOT NULL,
  `enable_stock` tinyint(1) NOT NULL DEFAULT 0,
  `alert_quantity` decimal(22,4) DEFAULT NULL,
  `sku` varchar(191) NOT NULL,
  `barcode_type` enum('C39','C128','EAN13','EAN8','UPCA','UPCE') DEFAULT 'C128',
  `expiry_period` decimal(4,2) DEFAULT NULL,
  `expiry_period_type` enum('days','months') DEFAULT NULL,
  `enable_sr_no` tinyint(1) NOT NULL DEFAULT 0,
  `weight` varchar(191) DEFAULT NULL,
  `product_custom_field1` varchar(191) DEFAULT NULL,
  `product_custom_field2` varchar(191) DEFAULT NULL,
  `product_custom_field3` varchar(191) DEFAULT NULL,
  `product_custom_field4` varchar(191) DEFAULT NULL,
  `product_custom_field5` varchar(191) DEFAULT NULL,
  `product_custom_field6` varchar(191) DEFAULT NULL,
  `product_custom_field7` varchar(191) DEFAULT NULL,
  `product_custom_field8` varchar(191) DEFAULT NULL,
  `product_custom_field9` varchar(191) DEFAULT NULL,
  `product_custom_field10` varchar(191) DEFAULT NULL,
  `product_custom_field11` varchar(191) DEFAULT NULL,
  `product_custom_field12` varchar(191) DEFAULT NULL,
  `product_custom_field13` varchar(191) DEFAULT NULL,
  `product_custom_field14` varchar(191) DEFAULT NULL,
  `product_custom_field15` varchar(191) DEFAULT NULL,
  `product_custom_field16` varchar(191) DEFAULT NULL,
  `product_custom_field17` varchar(191) DEFAULT NULL,
  `product_custom_field18` varchar(191) DEFAULT NULL,
  `product_custom_field19` varchar(191) DEFAULT NULL,
  `product_custom_field20` varchar(191) DEFAULT NULL,
  `image` varchar(191) DEFAULT NULL,
  `product_description` text DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `preparation_time_in_minutes` int(11) DEFAULT NULL,
  `warranty_id` int(11) DEFAULT NULL,
  `is_inactive` tinyint(1) NOT NULL DEFAULT 0,
  `not_for_selling` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`id`, `name`, `business_id`, `type`, `unit_id`, `secondary_unit_id`, `sub_unit_ids`, `brand_id`, `category_id`, `sub_category_id`, `tax`, `tax_type`, `enable_stock`, `alert_quantity`, `sku`, `barcode_type`, `expiry_period`, `expiry_period_type`, `enable_sr_no`, `weight`, `product_custom_field1`, `product_custom_field2`, `product_custom_field3`, `product_custom_field4`, `product_custom_field5`, `product_custom_field6`, `product_custom_field7`, `product_custom_field8`, `product_custom_field9`, `product_custom_field10`, `product_custom_field11`, `product_custom_field12`, `product_custom_field13`, `product_custom_field14`, `product_custom_field15`, `product_custom_field16`, `product_custom_field17`, `product_custom_field18`, `product_custom_field19`, `product_custom_field20`, `image`, `product_description`, `created_by`, `preparation_time_in_minutes`, `warranty_id`, `is_inactive`, `not_for_selling`, `created_at`, `updated_at`) VALUES
(1, 'Water Base Int. Sealer -White 18 Ltr', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '844421', 'C128', NULL, NULL, 0, '18L', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793361215_water-based-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 11:53:35', '2026-10-30 13:27:12'),
(2, 'Water Base Int. Sealer-White 3.64 Ltr', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, NULL, '844422', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793363214_water-based-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 12:26:54', '2026-10-30 13:23:36'),
(3, 'Water Base Int. Sealer-White 0.91 Ltr', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, NULL, '844423', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793363319_water-based-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 12:28:39', '2026-10-30 13:35:35'),
(4, 'Weather Care Ext. Sealer-White 18 Ltr', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, 3.0000, '844001', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793366431_weather-care-ext-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 13:18:49', '2026-10-30 13:36:11'),
(5, 'Weather Care Ext. Sealer-White 3.64 Ltr', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, 3.0000, '844002', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793367580_weather-care-ext-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 13:38:39', '2026-10-30 13:39:40'),
(6, 'Weather Care Ext. Sealer-White 0.91 Ltr', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '803893', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793367750_weather-care-ext-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 13:42:30', '2026-10-30 13:42:30'),
(7, 'WB Wall Putty Sealer-White 25 Kg', 1, 'single', 7, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '844431', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793367921_water-based-putty.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 13:45:21', '2026-10-30 13:50:20'),
(8, 'WB Wall Putty Sealer-White 5 Kg', 1, 'single', 8, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '844432', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793368126_water-based-putty.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-30 13:48:46', '2026-10-30 13:50:43'),
(9, 'Feather Silk Metallic-Gold 0.900 Ltr', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, 3.0000, '846361', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793416194_download.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:09:54', '2026-10-31 03:09:54'),
(10, 'Feather Silk Metallic-Gold 0.200 Ltr', 1, 'single', 9, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, 3.0000, '846362', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793416408_download.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:13:28', '2026-10-31 03:13:28'),
(11, 'Feather Silk Metallic-Silver 0.900ml', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, NULL, '846936', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793416629_download.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:17:09', '2026-10-31 03:17:09'),
(12, 'Feather Silk Metallic-Silver 0.200ml', 1, 'single', 9, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846935', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793416785_download.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:19:45', '2026-10-31 03:19:45'),
(13, 'SPD RB-1 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845751', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793416983_images.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:23:03', '2026-10-31 03:23:03'),
(14, 'SPD RB-1 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845752', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793417087_images.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:24:47', '2026-10-31 03:24:47'),
(15, 'SPD RB-1 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845753', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793417264_images.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:27:44', '2026-10-31 03:27:44'),
(16, 'Rockcem Cement Paint White- 40 kg', 1, 'single', 10, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844671', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793417519_rockcem-cement-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:31:59', '2026-10-31 03:31:59'),
(17, 'Rockcem Cement Paint White- 20 kg', 1, 'single', 11, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844672', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793418149_rockcem-cement-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:42:29', '2026-10-31 03:42:29'),
(18, 'Rockcem Cement Paint White- 5 kg', 1, 'single', 8, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844673', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793418297_rockcem-cement-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:44:57', '2026-10-31 03:44:57'),
(19, 'Weather Care Ext. Emulsion -Black 3.64 Ltr', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845193', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793418606_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:50:06', '2026-10-31 03:50:06'),
(20, 'Weather Care Ext. Emulsion -Black 0.91 Ltr', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845192', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793418768_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:52:48', '2026-11-02 12:34:42'),
(21, 'Damp Protector Primer-18 Ltr', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846286', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793419062_damp-proof-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 03:57:42', '2026-10-31 03:57:42'),
(22, 'Damp Protector Primer-3.6 Ltr', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846287', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793419245_damp-proof-sealer.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 04:00:45', '2026-10-31 04:00:45'),
(23, 'All Purpose Putty-White 20 Kg', 1, 'single', 11, NULL, NULL, 1, 3, NULL, NULL, 'inclusive', 1, NULL, '846084', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793419467_images-3.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 04:04:27', '2026-10-31 04:06:31'),
(24, 'All Purpose Putty-White 4 Kg', 1, 'single', 5, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '846083', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793422118_images-4.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 04:47:53', '2026-10-31 04:48:38'),
(25, 'Rainbow Spray Paint- Suzuki Red (131)', 1, 'single', 12, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846069', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793422438_rainbow-spray-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 04:53:58', '2026-10-31 04:53:58'),
(26, 'Rainbow Spray Paint- Blue (21)', 1, 'single', 12, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845744', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793422755_rainbow-spray-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 04:59:15', '2026-10-31 04:59:15'),
(27, 'Rainbow Spray Paint- CNG Green (217)', 1, 'single', 12, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846070', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793422827_rainbow-spray-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:00:27', '2026-10-31 05:00:27'),
(28, 'Rainbow Spray Paint- Silver (36)', 1, 'single', 12, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846293', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793422908_rainbow-spray-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:01:48', '2026-10-31 05:01:48'),
(29, 'Rainbow Spray Paint- White Gloss (40)', 1, 'single', 12, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845745', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793422983_rainbow-spray-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:03:03', '2026-10-31 05:03:03'),
(30, 'Rainbow Spray Paint- Art Yellow (41)', 1, 'single', 12, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '846067', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793423117_rainbow-spray-paint.webp', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:05:17', '2026-10-31 05:05:17'),
(31, 'Sand Paper-P120', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845895', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793423549_images-5.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:12:29', '2026-10-31 05:12:29'),
(32, 'Emery Paper -120 RB Chikon', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845909', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793423751_images-6.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:15:51', '2026-10-31 05:15:51'),
(33, 'Paint Brush -1\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845881', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793424477_100.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:27:57', '2026-11-02 12:28:39'),
(34, 'Paint Brush -1.5\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845882', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793424567_15.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:29:27', '2026-10-31 05:29:27'),
(35, 'Paint Brush -2\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845883', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793424761_20.avif', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:32:41', '2026-11-02 12:29:25'),
(36, 'Paint Brush-2.5\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845884', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793425101_20.avif', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:38:21', '2026-10-31 05:38:21'),
(37, 'Paint Brush -3\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'inclusive', 1, NULL, '845885', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793425299_30.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:41:39', '2026-11-02 12:30:12'),
(38, 'Paint Brush -4\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845886', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793425379_400.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:42:59', '2026-11-02 12:32:45'),
(39, 'Paint Brush -5\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845887', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793425587_50.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:46:27', '2026-11-02 12:33:20'),
(40, 'Masking Tape - 1\'\'', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845440', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793425787_images-7.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:49:47', '2026-10-31 05:49:47'),
(41, 'Masking Tape - 2\"', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845565', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793425960_images-8.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 05:52:40', '2026-10-31 05:52:40'),
(42, 'APE RB-1 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'inclusive', 1, NULL, '845723', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793444412_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:00:12', '2026-10-31 11:00:12'),
(43, 'APE RB-1 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845721', 'C128', NULL, NULL, 0, '18L', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793444591_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:03:11', '2026-11-01 10:48:46'),
(44, 'APE RB-1 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845722', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793444650_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:04:10', '2026-11-01 10:51:12'),
(45, 'APE RB-2 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845726', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793444826_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:07:06', '2026-10-31 11:07:06'),
(46, 'APE RB-2 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845724', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793444916_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:08:36', '2026-11-01 10:49:38'),
(47, 'APE RB-2 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 2, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845725', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793445060_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:11:00', '2026-11-01 10:54:10'),
(48, 'APE RB-3 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845729', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793445474_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:17:54', '2026-10-31 11:17:54'),
(49, 'APE RB-3 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845727', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793445542_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:19:02', '2026-11-01 10:50:09'),
(50, 'APE RB-3 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845728', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793445607_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:20:07', '2026-11-01 10:52:47'),
(51, 'APE RB-N (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845732', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793445672_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:21:12', '2026-10-31 11:21:12'),
(52, 'APE RB-N (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845730', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793445742_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:22:22', '2026-11-01 10:50:40'),
(53, 'APE RB-N (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845731', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793445804_f1233ec4ff53fe8709ee65123750939e04-acroplast-18l.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:23:24', '2026-11-01 10:53:30'),
(54, 'Feather Silk RB-1 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845812', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793446328_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:32:08', '2026-10-31 11:32:08'),
(55, 'Feather Silk RB-1 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845835', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793446475_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:34:35', '2026-10-31 11:34:35'),
(56, 'Feather Silk RB-1 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845811', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793446622_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:37:02', '2026-10-31 11:37:02'),
(57, 'Feather Silk RB-2 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845814', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793446716_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:38:36', '2026-10-31 11:38:36'),
(58, 'Feather Silk RB-2 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845836', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793446837_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:40:37', '2026-10-31 11:40:37'),
(59, 'Feather Silk RB-2 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845813', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793446956_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:42:36', '2026-10-31 11:42:36'),
(60, 'Feather Silk RB-3 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845816', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793447047_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:44:07', '2026-10-31 11:44:07'),
(61, 'Feather Silk RB-3 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845837', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793447110_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:45:10', '2026-10-31 11:45:10'),
(62, 'Feather Silk RB-3 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845815', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793447184_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:46:24', '2026-10-31 11:46:24'),
(63, 'Feather Silk RB-N (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 2, 1, NULL, NULL, 'exclusive', 1, NULL, '845818', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793447376_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:49:36', '2026-10-31 11:49:36'),
(64, 'Feather Silk RB-N (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845838', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793447545_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:52:25', '2026-10-31 11:52:25'),
(65, 'Feather Silk RB-N (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845817', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793447698_images-2.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:54:58', '2026-10-31 11:54:58'),
(66, 'WC RB-1 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845783', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793447879_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 11:57:59', '2026-11-01 04:32:21'),
(67, 'WC RB-1 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845781', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793448010_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:00:10', '2026-10-31 12:00:10'),
(68, 'WC RB-1 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845782', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793448254_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:04:14', '2026-10-31 12:04:14'),
(69, 'WC RB-2 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845786', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793448378_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:06:18', '2026-11-01 04:33:07'),
(70, 'WC RB-2 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845784', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793448480_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:08:00', '2026-10-31 12:08:00'),
(71, 'WC RB-2 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845785', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793448685_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:11:25', '2026-10-31 12:11:25'),
(72, 'WC RB-3 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845789', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793448835_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:13:55', '2026-11-01 04:34:01'),
(73, 'WC RB-3 (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845787', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793449003_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:16:43', '2026-10-31 12:16:43'),
(74, 'WC RB-3 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845788', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793449155_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:19:15', '2026-10-31 12:19:15'),
(75, 'WC RB-N (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 2, 1, NULL, NULL, 'exclusive', 1, NULL, '845792', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793449274_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:21:14', '2026-11-01 04:34:42'),
(76, 'WC RB-N (18 Ltr)', 1, 'single', 4, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845790', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793449403_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:23:23', '2026-10-31 12:23:23'),
(77, 'WC RB-N (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845791', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793449551_weather-care.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-10-31 12:25:51', '2026-10-31 12:25:51'),
(78, 'SSE RB-1 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845846', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793500730_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 02:38:50', '2026-11-01 02:38:50'),
(79, 'SSE RB-1 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845845', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793502340_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:05:40', '2026-11-01 03:05:40'),
(80, 'SSE RB-2 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845848', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793502482_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:08:02', '2026-11-01 03:08:02'),
(81, 'SSE RB-2 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845847', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793502568_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:09:28', '2026-11-01 03:09:28'),
(82, 'SSE RB-3 (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845850', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793502803_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:13:23', '2026-11-01 03:13:23'),
(83, 'SSE RB-3 (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845849', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793502884_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:14:44', '2026-11-01 03:14:44'),
(84, 'SSE RB-N (0.90 Ltr)', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, 3.0000, '845852', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793502981_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:16:21', '2026-11-01 03:16:21'),
(85, 'SSE RB-N (3.60 Ltr)', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '845851', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793503059_synglo-super-gloss-enamel.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:17:39', '2026-11-01 03:17:39'),
(86, 'Action China Formica 6\'\'', 1, 'single', 13, NULL, NULL, 2, 3, NULL, NULL, 'exclusive', 1, NULL, '845637', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793503420_formika-scraper.avif', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:23:40', '2026-11-01 03:58:53'),
(87, 'Action China Formica 8\'\'', 1, 'single', 13, NULL, NULL, 2, 3, NULL, NULL, 'exclusive', 1, NULL, '845638', 'C128', NULL, NULL, 0, NULL, '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '', '1793503490_formika-scraper.avif', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:24:50', '2026-11-01 03:59:16'),
(88, 'Rainbow Thinner T-6 (0.5 Ltr)', 1, 'single', 12, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '844014', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793503918_t6.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:31:58', '2026-11-01 03:31:58'),
(89, 'Rainbow Thinner T-6 (1 Ltr)', 1, 'single', 6, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '803891', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793504014_t6.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:33:34', '2026-11-01 03:33:34'),
(90, 'Chalk Powder (E)', 1, 'single', 14, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845896', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793504386_images-13.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:39:46', '2026-11-01 03:39:46'),
(91, 'Chalk Powder (P)', 1, 'single', 14, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845106', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793504525_images-13.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:42:05', '2026-11-01 03:42:05'),
(92, 'Roller Foam 4\"(Blue)', 1, 'single', 13, NULL, NULL, 1, 2, NULL, NULL, 'exclusive', 1, NULL, '845938', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793505109_s-l300.jpg', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:51:49', '2026-11-01 03:51:49'),
(93, 'Roller Handel 4”', 1, 'single', 13, NULL, NULL, 1, 2, NULL, NULL, 'exclusive', 1, NULL, '845937', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793505475_4-set-roller.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 03:57:55', '2026-11-01 03:57:55'),
(94, 'Roller Foam 9\'\' (Orange)', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845561', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793505702_9f.png', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 04:01:42', '2026-11-01 04:01:42'),
(95, 'Roller Handel 9”', 1, 'single', 13, NULL, NULL, 1, 3, NULL, NULL, 'exclusive', 1, NULL, '845687', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793505834_4-roller.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 04:03:54', '2026-11-01 04:03:54'),
(96, 'Paint Roller 9\'\' Orange (Cotton)', 1, 'single', 13, NULL, NULL, 2, 3, NULL, NULL, 'exclusive', 1, NULL, '845226', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793505921_9set.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 04:05:21', '2026-11-01 04:05:21'),
(97, 'Bitter Chocolate 0.455 Ltr', 1, 'single', 15, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844254', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793511666_synglo.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 05:41:06', '2026-11-01 05:41:06'),
(98, 'Bitter Chocolate 3.64 Ltr', 1, 'single', 5, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844252', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793511737_synglo.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 05:42:17', '2026-11-01 05:42:17'),
(99, 'Bitter Chocolate 0.91 Ltr', 1, 'single', 6, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844253', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793511831_synglo.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 05:43:51', '2026-11-01 05:43:51'),
(100, 'Synglo- Black 0.455 Ltr', 1, 'single', 16, NULL, NULL, 1, 1, NULL, NULL, 'exclusive', 1, NULL, '844224', 'C128', NULL, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '1793512080_synglo.webp', NULL, 1, NULL, NULL, 0, 0, '2026-11-01 05:48:00', '2026-11-01 05:48:00');

-- --------------------------------------------------------

--
-- Table structure for table `product_locations`
--

CREATE TABLE `product_locations` (
  `product_id` int(11) NOT NULL,
  `location_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `product_locations`
--

INSERT INTO `product_locations` (`product_id`, `location_id`) VALUES
(1, 1),
(2, 1),
(3, 1),
(4, 1),
(5, 1),
(6, 1),
(7, 1),
(8, 1),
(9, 1),
(10, 1),
(11, 1),
(12, 1),
(13, 1),
(14, 1),
(15, 1),
(16, 1),
(17, 1),
(18, 1),
(19, 1),
(20, 1),
(21, 1),
(22, 1),
(23, 1),
(24, 1),
(25, 1),
(26, 1),
(27, 1),
(28, 1),
(29, 1),
(30, 1),
(31, 1),
(32, 1),
(33, 1),
(34, 1),
(35, 1),
(36, 1),
(37, 1),
(38, 1),
(39, 1),
(40, 1),
(41, 1),
(42, 1),
(43, 1),
(44, 1),
(45, 1),
(46, 1),
(47, 1),
(48, 1),
(49, 1),
(50, 1),
(51, 1),
(52, 1),
(53, 1),
(54, 1),
(55, 1),
(56, 1),
(57, 1),
(58, 1),
(59, 1),
(60, 1),
(61, 1),
(62, 1),
(63, 1),
(64, 1),
(65, 1),
(66, 1),
(67, 1),
(68, 1),
(69, 1),
(70, 1),
(71, 1),
(72, 1),
(73, 1),
(74, 1),
(75, 1),
(76, 1),
(77, 1),
(78, 1),
(79, 1),
(80, 1),
(81, 1),
(82, 1),
(83, 1),
(84, 1),
(85, 1),
(86, 1),
(87, 1),
(88, 1),
(89, 1),
(90, 1),
(91, 1),
(92, 1),
(93, 1),
(94, 1),
(95, 1),
(96, 1),
(97, 1),
(98, 1),
(99, 1),
(100, 1);

-- --------------------------------------------------------

--
-- Table structure for table `product_racks`
--

CREATE TABLE `product_racks` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `location_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `rack` varchar(191) DEFAULT NULL,
  `row` varchar(191) DEFAULT NULL,
  `position` varchar(191) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `product_variations`
--

CREATE TABLE `product_variations` (
  `id` int(10) UNSIGNED NOT NULL,
  `variation_template_id` int(11) DEFAULT NULL,
  `name` varchar(191) NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `is_dummy` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `product_variations`
--

INSERT INTO `product_variations` (`id`, `variation_template_id`, `name`, `product_id`, `is_dummy`, `created_at`, `updated_at`) VALUES
(1, NULL, 'DUMMY', 1, 1, '2026-10-30 11:53:35', '2026-10-30 11:53:35'),
(2, NULL, 'DUMMY', 2, 1, '2026-10-30 12:26:54', '2026-10-30 12:26:54'),
(3, NULL, 'DUMMY', 3, 1, '2026-10-30 12:28:39', '2026-10-30 12:28:39'),
(4, NULL, 'DUMMY', 4, 1, '2026-10-30 13:18:49', '2026-10-30 13:18:49'),
(5, NULL, 'DUMMY', 5, 1, '2026-10-30 13:38:39', '2026-10-30 13:38:39'),
(6, NULL, 'DUMMY', 6, 1, '2026-10-30 13:42:30', '2026-10-30 13:42:30'),
(7, NULL, 'DUMMY', 7, 1, '2026-10-30 13:45:21', '2026-10-30 13:45:21'),
(8, NULL, 'DUMMY', 8, 1, '2026-10-30 13:48:46', '2026-10-30 13:48:46'),
(9, NULL, 'DUMMY', 9, 1, '2026-10-31 03:09:54', '2026-10-31 03:09:54'),
(10, NULL, 'DUMMY', 10, 1, '2026-10-31 03:13:28', '2026-10-31 03:13:28'),
(11, NULL, 'DUMMY', 11, 1, '2026-10-31 03:17:09', '2026-10-31 03:17:09'),
(12, NULL, 'DUMMY', 12, 1, '2026-10-31 03:19:45', '2026-10-31 03:19:45'),
(13, NULL, 'DUMMY', 13, 1, '2026-10-31 03:23:03', '2026-10-31 03:23:03'),
(14, NULL, 'DUMMY', 14, 1, '2026-10-31 03:24:47', '2026-10-31 03:24:47'),
(15, NULL, 'DUMMY', 15, 1, '2026-10-31 03:27:44', '2026-10-31 03:27:44'),
(16, NULL, 'DUMMY', 16, 1, '2026-10-31 03:31:59', '2026-10-31 03:31:59'),
(17, NULL, 'DUMMY', 17, 1, '2026-10-31 03:42:29', '2026-10-31 03:42:29'),
(18, NULL, 'DUMMY', 18, 1, '2026-10-31 03:44:57', '2026-10-31 03:44:57'),
(19, NULL, 'DUMMY', 19, 1, '2026-10-31 03:50:06', '2026-10-31 03:50:06'),
(20, NULL, 'DUMMY', 20, 1, '2026-10-31 03:52:48', '2026-10-31 03:52:48'),
(21, NULL, 'DUMMY', 21, 1, '2026-10-31 03:57:42', '2026-10-31 03:57:42'),
(22, NULL, 'DUMMY', 22, 1, '2026-10-31 04:00:45', '2026-10-31 04:00:45'),
(23, NULL, 'DUMMY', 23, 1, '2026-10-31 04:04:27', '2026-10-31 04:04:27'),
(24, NULL, 'DUMMY', 24, 1, '2026-10-31 04:47:53', '2026-10-31 04:47:53'),
(25, NULL, 'DUMMY', 25, 1, '2026-10-31 04:53:58', '2026-10-31 04:53:58'),
(26, NULL, 'DUMMY', 26, 1, '2026-10-31 04:59:15', '2026-10-31 04:59:15'),
(27, NULL, 'DUMMY', 27, 1, '2026-10-31 05:00:27', '2026-10-31 05:00:27'),
(28, NULL, 'DUMMY', 28, 1, '2026-10-31 05:01:48', '2026-10-31 05:01:48'),
(29, NULL, 'DUMMY', 29, 1, '2026-10-31 05:03:03', '2026-10-31 05:03:03'),
(30, NULL, 'DUMMY', 30, 1, '2026-10-31 05:05:17', '2026-10-31 05:05:17'),
(31, NULL, 'DUMMY', 31, 1, '2026-10-31 05:12:29', '2026-10-31 05:12:29'),
(32, NULL, 'DUMMY', 32, 1, '2026-10-31 05:15:51', '2026-10-31 05:15:51'),
(33, NULL, 'DUMMY', 33, 1, '2026-10-31 05:27:57', '2026-10-31 05:27:57'),
(34, NULL, 'DUMMY', 34, 1, '2026-10-31 05:29:27', '2026-10-31 05:29:27'),
(35, NULL, 'DUMMY', 35, 1, '2026-10-31 05:32:41', '2026-10-31 05:32:41'),
(36, NULL, 'DUMMY', 36, 1, '2026-10-31 05:38:21', '2026-10-31 05:38:21'),
(37, NULL, 'DUMMY', 37, 1, '2026-10-31 05:41:39', '2026-10-31 05:41:39'),
(38, NULL, 'DUMMY', 38, 1, '2026-10-31 05:42:59', '2026-10-31 05:42:59'),
(39, NULL, 'DUMMY', 39, 1, '2026-10-31 05:46:27', '2026-10-31 05:46:27'),
(40, NULL, 'DUMMY', 40, 1, '2026-10-31 05:49:47', '2026-10-31 05:49:47'),
(41, NULL, 'DUMMY', 41, 1, '2026-10-31 05:52:40', '2026-10-31 05:52:40'),
(42, NULL, 'DUMMY', 42, 1, '2026-10-31 11:00:12', '2026-10-31 11:00:12'),
(43, NULL, 'DUMMY', 43, 1, '2026-10-31 11:03:11', '2026-10-31 11:03:11'),
(44, NULL, 'DUMMY', 44, 1, '2026-10-31 11:04:10', '2026-10-31 11:04:10'),
(45, NULL, 'DUMMY', 45, 1, '2026-10-31 11:07:06', '2026-10-31 11:07:06'),
(46, NULL, 'DUMMY', 46, 1, '2026-10-31 11:08:36', '2026-10-31 11:08:36'),
(47, NULL, 'DUMMY', 47, 1, '2026-10-31 11:11:00', '2026-10-31 11:11:00'),
(48, NULL, 'DUMMY', 48, 1, '2026-10-31 11:17:54', '2026-10-31 11:17:54'),
(49, NULL, 'DUMMY', 49, 1, '2026-10-31 11:19:02', '2026-10-31 11:19:02'),
(50, NULL, 'DUMMY', 50, 1, '2026-10-31 11:20:07', '2026-10-31 11:20:07'),
(51, NULL, 'DUMMY', 51, 1, '2026-10-31 11:21:12', '2026-10-31 11:21:12'),
(52, NULL, 'DUMMY', 52, 1, '2026-10-31 11:22:22', '2026-10-31 11:22:22'),
(53, NULL, 'DUMMY', 53, 1, '2026-10-31 11:23:24', '2026-10-31 11:23:24'),
(54, NULL, 'DUMMY', 54, 1, '2026-10-31 11:32:08', '2026-10-31 11:32:08'),
(55, NULL, 'DUMMY', 55, 1, '2026-10-31 11:34:35', '2026-10-31 11:34:35'),
(56, NULL, 'DUMMY', 56, 1, '2026-10-31 11:37:02', '2026-10-31 11:37:02'),
(57, NULL, 'DUMMY', 57, 1, '2026-10-31 11:38:36', '2026-10-31 11:38:36'),
(58, NULL, 'DUMMY', 58, 1, '2026-10-31 11:40:37', '2026-10-31 11:40:37'),
(59, NULL, 'DUMMY', 59, 1, '2026-10-31 11:42:36', '2026-10-31 11:42:36'),
(60, NULL, 'DUMMY', 60, 1, '2026-10-31 11:44:07', '2026-10-31 11:44:07'),
(61, NULL, 'DUMMY', 61, 1, '2026-10-31 11:45:10', '2026-10-31 11:45:10'),
(62, NULL, 'DUMMY', 62, 1, '2026-10-31 11:46:24', '2026-10-31 11:46:24'),
(63, NULL, 'DUMMY', 63, 1, '2026-10-31 11:49:36', '2026-10-31 11:49:36'),
(64, NULL, 'DUMMY', 64, 1, '2026-10-31 11:52:25', '2026-10-31 11:52:25'),
(65, NULL, 'DUMMY', 65, 1, '2026-10-31 11:54:58', '2026-10-31 11:54:58'),
(66, NULL, 'DUMMY', 66, 1, '2026-10-31 11:57:59', '2026-10-31 11:57:59'),
(67, NULL, 'DUMMY', 67, 1, '2026-10-31 12:00:10', '2026-10-31 12:00:10'),
(68, NULL, 'DUMMY', 68, 1, '2026-10-31 12:04:14', '2026-10-31 12:04:14'),
(69, NULL, 'DUMMY', 69, 1, '2026-10-31 12:06:18', '2026-10-31 12:06:18'),
(70, NULL, 'DUMMY', 70, 1, '2026-10-31 12:08:00', '2026-10-31 12:08:00'),
(71, NULL, 'DUMMY', 71, 1, '2026-10-31 12:11:25', '2026-10-31 12:11:25'),
(72, NULL, 'DUMMY', 72, 1, '2026-10-31 12:13:55', '2026-10-31 12:13:55'),
(73, NULL, 'DUMMY', 73, 1, '2026-10-31 12:16:43', '2026-10-31 12:16:43'),
(74, NULL, 'DUMMY', 74, 1, '2026-10-31 12:19:15', '2026-10-31 12:19:15'),
(75, NULL, 'DUMMY', 75, 1, '2026-10-31 12:21:14', '2026-10-31 12:21:14'),
(76, NULL, 'DUMMY', 76, 1, '2026-10-31 12:23:23', '2026-10-31 12:23:23'),
(77, NULL, 'DUMMY', 77, 1, '2026-10-31 12:25:51', '2026-10-31 12:25:51'),
(78, NULL, 'DUMMY', 78, 1, '2026-11-01 02:38:50', '2026-11-01 02:38:50'),
(79, NULL, 'DUMMY', 79, 1, '2026-11-01 03:05:40', '2026-11-01 03:05:40'),
(80, NULL, 'DUMMY', 80, 1, '2026-11-01 03:08:02', '2026-11-01 03:08:02'),
(81, NULL, 'DUMMY', 81, 1, '2026-11-01 03:09:28', '2026-11-01 03:09:28'),
(82, NULL, 'DUMMY', 82, 1, '2026-11-01 03:13:23', '2026-11-01 03:13:23'),
(83, NULL, 'DUMMY', 83, 1, '2026-11-01 03:14:44', '2026-11-01 03:14:44'),
(84, NULL, 'DUMMY', 84, 1, '2026-11-01 03:16:21', '2026-11-01 03:16:21'),
(85, NULL, 'DUMMY', 85, 1, '2026-11-01 03:17:39', '2026-11-01 03:17:39'),
(86, NULL, 'DUMMY', 86, 1, '2026-11-01 03:23:40', '2026-11-01 03:23:40'),
(87, NULL, 'DUMMY', 87, 1, '2026-11-01 03:24:50', '2026-11-01 03:24:50'),
(88, NULL, 'DUMMY', 88, 1, '2026-11-01 03:31:58', '2026-11-01 03:31:58'),
(89, NULL, 'DUMMY', 89, 1, '2026-11-01 03:33:34', '2026-11-01 03:33:34'),
(90, NULL, 'DUMMY', 90, 1, '2026-11-01 03:39:46', '2026-11-01 03:39:46'),
(91, NULL, 'DUMMY', 91, 1, '2026-11-01 03:42:05', '2026-11-01 03:42:05'),
(92, NULL, 'DUMMY', 92, 1, '2026-11-01 03:51:49', '2026-11-01 03:51:49'),
(93, NULL, 'DUMMY', 93, 1, '2026-11-01 03:57:55', '2026-11-01 03:57:55'),
(94, NULL, 'DUMMY', 94, 1, '2026-11-01 04:01:42', '2026-11-01 04:01:42'),
(95, NULL, 'DUMMY', 95, 1, '2026-11-01 04:03:54', '2026-11-01 04:03:54'),
(96, NULL, 'DUMMY', 96, 1, '2026-11-01 04:05:21', '2026-11-01 04:05:21'),
(97, NULL, 'DUMMY', 97, 1, '2026-11-01 05:41:06', '2026-11-01 05:41:06'),
(98, NULL, 'DUMMY', 98, 1, '2026-11-01 05:42:17', '2026-11-01 05:42:17'),
(99, NULL, 'DUMMY', 99, 1, '2026-11-01 05:43:51', '2026-11-01 05:43:51'),
(100, NULL, 'DUMMY', 100, 1, '2026-11-01 05:48:00', '2026-11-01 05:48:00');

-- --------------------------------------------------------

--
-- Table structure for table `purchase_lines`
--

CREATE TABLE `purchase_lines` (
  `id` int(10) UNSIGNED NOT NULL,
  `transaction_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `variation_id` int(10) UNSIGNED NOT NULL,
  `quantity` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `secondary_unit_quantity` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `pp_without_discount` decimal(22,4) NOT NULL DEFAULT 0.0000 COMMENT 'Purchase price before inline discounts',
  `discount_percent` decimal(5,2) NOT NULL DEFAULT 0.00 COMMENT 'Inline discount percentage',
  `purchase_price` decimal(22,4) NOT NULL,
  `purchase_price_inc_tax` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `item_tax` decimal(22,4) NOT NULL COMMENT 'Tax for one quantity',
  `tax_id` int(10) UNSIGNED DEFAULT NULL,
  `purchase_requisition_line_id` int(11) DEFAULT NULL,
  `purchase_order_line_id` int(11) DEFAULT NULL,
  `quantity_sold` decimal(22,4) NOT NULL DEFAULT 0.0000 COMMENT 'Quanity sold from this purchase line',
  `quantity_adjusted` decimal(22,4) NOT NULL DEFAULT 0.0000 COMMENT 'Quanity adjusted in stock adjustment from this purchase line',
  `quantity_returned` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `po_quantity_purchased` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `mfg_quantity_used` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `mfg_date` date DEFAULT NULL,
  `exp_date` date DEFAULT NULL,
  `lot_number` varchar(191) DEFAULT NULL,
  `sub_unit_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `purchase_lines`
--

INSERT INTO `purchase_lines` (`id`, `transaction_id`, `product_id`, `variation_id`, `quantity`, `secondary_unit_quantity`, `pp_without_discount`, `discount_percent`, `purchase_price`, `purchase_price_inc_tax`, `item_tax`, `tax_id`, `purchase_requisition_line_id`, `purchase_order_line_id`, `quantity_sold`, `quantity_adjusted`, `quantity_returned`, `po_quantity_purchased`, `mfg_quantity_used`, `mfg_date`, `exp_date`, `lot_number`, `sub_unit_id`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 4.0000, 0.0000, 3228.0000, 0.00, 3228.0000, 3228.0000, 0.0000, NULL, NULL, NULL, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 12:03:06', '2026-11-02 03:14:35'),
(2, 2, 4, 4, 9.0000, 0.0000, 3835.0000, 0.00, 3835.0000, 3835.0000, 0.0000, NULL, NULL, NULL, 2.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:19:58', '2026-11-02 03:14:35'),
(3, 3, 2, 2, 11.0000, 0.0000, 699.0000, 0.00, 699.0000, 699.0000, 0.0000, NULL, NULL, NULL, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:34:05', '2026-11-02 03:14:35'),
(4, 4, 3, 3, 12.0000, 0.0000, 237.0000, 0.00, 237.0000, 237.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:34:29', '2026-10-30 13:34:29'),
(5, 5, 5, 5, 9.0000, 0.0000, 878.0000, 0.00, 878.0000, 878.0000, 0.0000, NULL, NULL, NULL, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:39:09', '2026-11-02 03:14:35'),
(6, 6, 6, 6, 18.0000, 0.0000, 237.0000, 0.00, 237.0000, 237.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:43:03', '2026-10-30 13:43:03'),
(7, 7, 7, 7, 5.0000, 0.0000, 1788.0000, 0.00, 1788.0000, 1788.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:46:20', '2026-10-30 13:46:20'),
(8, 8, 8, 8, 5.0000, 0.0000, 416.0000, 0.00, 416.0000, 416.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-30 13:48:59', '2026-10-30 13:48:59'),
(9, 9, 9, 9, 12.0000, 0.0000, 1557.0000, 0.00, 1557.0000, 1557.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:10:18', '2026-10-31 03:10:18'),
(10, 10, 10, 10, 9.0000, 0.0000, 360.0000, 0.00, 360.0000, 360.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:14:56', '2026-10-31 03:14:56'),
(11, 11, 11, 11, 1.0000, 0.0000, 1557.0000, 0.00, 1557.0000, 1557.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:17:40', '2026-10-31 03:17:40'),
(12, 12, 12, 12, 12.0000, 0.0000, 360.0000, 0.00, 360.0000, 360.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:20:04', '2026-10-31 03:20:04'),
(13, 13, 13, 13, 3.0000, 0.0000, 1969.0000, 0.00, 1969.0000, 1969.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:23:15', '2026-10-31 03:23:15'),
(14, 14, 14, 14, 9.0000, 0.0000, 435.0000, 0.00, 435.0000, 435.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:25:02', '2026-10-31 03:25:02'),
(15, 15, 15, 15, 21.0000, 0.0000, 124.0000, 0.00, 124.0000, 124.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:28:11', '2026-10-31 03:28:11'),
(16, 16, 16, 16, 5.0000, 0.0000, 3123.0000, 0.00, 3123.0000, 3123.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:32:12', '2026-10-31 03:32:12'),
(17, 17, 17, 17, 4.0000, 0.0000, 1680.0000, 0.00, 1680.0000, 1680.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:42:50', '2026-10-31 03:42:50'),
(18, 18, 18, 18, 3.0000, 0.0000, 475.0000, 0.00, 475.0000, 475.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:45:50', '2026-10-31 03:45:50'),
(19, 19, 19, 19, 6.0000, 0.0000, 1570.0000, 0.00, 1570.0000, 1570.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:51:10', '2026-10-31 03:51:10'),
(20, 20, 20, 20, 12.0000, 0.0000, 438.0000, 0.00, 438.0000, 438.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:52:59', '2026-11-02 12:35:02'),
(21, 21, 21, 21, 2.0000, 0.0000, 5200.0000, 0.00, 5200.0000, 5200.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 03:58:53', '2026-10-31 03:58:53'),
(22, 22, 22, 22, 4.0000, 0.0000, 1096.0000, 0.00, 1096.0000, 1096.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 04:00:57', '2026-10-31 04:00:57'),
(23, 23, 23, 23, 2.0000, 0.0000, 1349.0000, 0.00, 1349.0000, 1349.0000, 0.0000, NULL, NULL, NULL, 2.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 04:05:05', '2026-12-15 15:15:35'),
(24, 24, 24, 24, 2.0000, 0.0000, 390.0000, 0.00, 390.0000, 390.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 04:48:16', '2026-10-31 04:48:16'),
(25, 25, 25, 25, 4.0000, 0.0000, 125.0000, 0.00, 125.0000, 125.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 04:54:21', '2026-10-31 04:54:21'),
(26, 26, 26, 26, 12.0000, 0.0000, 125.0000, 0.00, 125.0000, 125.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 04:59:23', '2026-10-31 04:59:23'),
(27, 27, 27, 27, 29.0000, 0.0000, 125.0000, 0.00, 125.0000, 125.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:00:47', '2026-10-31 05:00:47'),
(28, 28, 28, 28, 24.0000, 0.0000, 125.0000, 0.00, 125.0000, 125.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:01:59', '2026-10-31 05:01:59'),
(29, 29, 29, 29, 38.0000, 0.0000, 125.0000, 0.00, 125.0000, 125.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:03:39', '2026-10-31 05:03:39'),
(30, 30, 30, 30, 4.0000, 0.0000, 125.0000, 0.00, 125.0000, 125.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:05:26', '2026-10-31 05:05:26'),
(31, 31, 31, 31, 27.0000, 0.0000, 23.0000, 0.00, 23.0000, 23.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:14:19', '2026-10-31 05:14:19'),
(32, 32, 32, 32, 395.0000, 0.0000, 23.0000, 0.00, 23.0000, 23.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:20:30', '2026-10-31 05:20:30'),
(33, 33, 33, 33, 75.0000, 0.0000, 22.0000, 0.00, 22.0000, 22.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:28:09', '2026-11-02 12:28:54'),
(34, 34, 34, 34, 38.0000, 0.0000, 30.0000, 0.00, 30.0000, 30.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:31:23', '2026-10-31 05:31:23'),
(35, 35, 38, 38, 28.0000, 0.0000, 95.0000, 0.00, 95.0000, 95.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:43:08', '2026-11-02 12:32:55'),
(36, 36, 40, 40, 7.0000, 0.0000, 28.0000, 0.00, 28.0000, 28.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:50:40', '2026-10-31 05:50:40'),
(37, 37, 41, 41, 32.0000, 0.0000, 47.0000, 0.00, 47.0000, 47.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 05:52:56', '2026-10-31 05:52:56'),
(39, 40, 55, 55, 6.0000, 0.0000, 9600.0000, 0.00, 9600.0000, 9600.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:34:47', '2026-10-31 11:34:47'),
(40, 41, 56, 56, 12.0000, 0.0000, 1953.0000, 0.00, 1953.0000, 1953.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:37:12', '2026-10-31 11:37:12'),
(41, 42, 58, 58, 3.0000, 0.0000, 9138.0000, 0.00, 9138.0000, 9138.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:40:47', '2026-10-31 11:40:47'),
(42, 43, 59, 59, 8.0000, 0.0000, 1869.0000, 0.00, 1869.0000, 1869.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:42:45', '2026-10-31 11:42:45'),
(43, 44, 61, 61, 4.0000, 0.0000, 8487.0000, 0.00, 8487.0000, 8487.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:45:19', '2026-10-31 11:45:19'),
(44, 45, 62, 62, 7.0000, 0.0000, 1698.0000, 0.00, 1698.0000, 1698.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:46:44', '2026-10-31 11:46:44'),
(45, 46, 64, 64, 4.0000, 0.0000, 7632.0000, 0.00, 7632.0000, 7632.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:53:12', '2026-10-31 11:53:12'),
(46, 47, 65, 65, 6.0000, 0.0000, 1539.0000, 0.00, 1539.0000, 1539.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 11:55:06', '2026-10-31 11:55:06'),
(47, 48, 67, 67, 7.0000, 0.0000, 6437.0000, 0.00, 6437.0000, 6437.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:01:25', '2026-10-31 12:01:25'),
(48, 49, 68, 68, 5.0000, 0.0000, 1402.0000, 0.00, 1402.0000, 1402.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:04:25', '2026-10-31 12:04:25'),
(49, 50, 70, 70, 7.0000, 0.0000, 6050.0000, 0.00, 6050.0000, 6050.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:09:08', '2026-10-31 12:09:08'),
(50, 51, 71, 71, 3.0000, 0.0000, 1284.0000, 0.00, 1284.0000, 1284.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:12:11', '2026-10-31 12:12:11'),
(51, 52, 73, 73, 3.0000, 0.0000, 5787.0000, 0.00, 5787.0000, 5787.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:17:00', '2026-10-31 12:17:00'),
(52, 53, 74, 74, 3.0000, 0.0000, 1227.0000, 0.00, 1227.0000, 1227.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:19:25', '2026-10-31 12:19:25'),
(53, 54, 76, 76, 5.0000, 0.0000, 5377.0000, 0.00, 5377.0000, 5377.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:23:35', '2026-10-31 12:23:35'),
(54, 55, 77, 77, 2.0000, 0.0000, 1091.0000, 0.00, 1091.0000, 1091.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-10-31 12:26:14', '2026-10-31 12:26:14'),
(55, 56, 78, 78, 10.0000, 0.0000, 404.0000, 0.00, 404.0000, 404.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 02:39:11', '2026-11-01 02:39:11'),
(56, 57, 79, 79, 2.0000, 0.0000, 1553.0000, 0.00, 1553.0000, 1553.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:06:24', '2026-11-01 03:06:24'),
(57, 58, 80, 80, 12.0000, 0.0000, 369.0000, 0.00, 369.0000, 369.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:08:16', '2026-11-01 03:08:16'),
(58, 59, 81, 81, 2.0000, 0.0000, 1456.0000, 0.00, 1456.0000, 1456.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:09:45', '2026-11-01 03:09:45'),
(59, 60, 82, 82, 8.0000, 0.0000, 355.0000, 0.00, 355.0000, 355.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:13:39', '2026-11-01 03:13:39'),
(60, 61, 83, 83, 3.0000, 0.0000, 1325.0000, 0.00, 1325.0000, 1325.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:14:56', '2026-11-01 03:14:56'),
(61, 62, 84, 84, 14.0000, 0.0000, 312.0000, 0.00, 312.0000, 312.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:16:31', '2026-11-01 03:16:31'),
(62, 63, 88, 88, 6.0000, 0.0000, 133.0000, 0.00, 133.0000, 133.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:32:14', '2026-11-01 03:32:14'),
(63, 64, 89, 89, 6.0000, 0.0000, 242.0000, 0.00, 242.0000, 242.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:33:44', '2026-11-01 03:33:44'),
(64, 65, 90, 90, 50.0000, 0.0000, 21.0000, 0.00, 21.0000, 21.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:40:14', '2026-11-01 03:40:14'),
(65, 66, 91, 91, 50.0000, 0.0000, 30.0000, 0.00, 30.0000, 30.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:42:19', '2026-11-01 03:42:19'),
(66, 67, 92, 92, 44.0000, 0.0000, 13.0000, 0.00, 13.0000, 13.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:55:59', '2026-11-01 03:55:59'),
(67, 68, 93, 93, 29.0000, 0.0000, 25.0000, 0.00, 25.0000, 25.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:58:12', '2026-11-01 03:58:12'),
(68, 69, 86, 86, 1.0000, 0.0000, 80.0000, 0.00, 80.0000, 80.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:59:02', '2026-11-01 03:59:02'),
(69, 70, 87, 87, 1.0000, 0.0000, 90.0000, 0.00, 90.0000, 90.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 03:59:23', '2026-11-01 03:59:23'),
(70, 71, 94, 94, 15.0000, 0.0000, 91.0000, 0.00, 91.0000, 91.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 04:02:01', '2026-11-01 04:02:01'),
(71, 72, 96, 96, 30.0000, 0.0000, 228.0000, 0.00, 228.0000, 228.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 04:05:37', '2026-11-01 04:05:37'),
(72, 74, 66, 66, 10.0000, 0.0000, 372.0000, 0.00, 372.0000, 372.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 04:32:32', '2026-11-01 04:32:32'),
(73, 75, 69, 69, 10.0000, 0.0000, 334.0000, 0.00, 334.0000, 334.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 04:33:17', '2026-11-01 04:33:17'),
(74, 76, 72, 72, 9.0000, 0.0000, 315.0000, 0.00, 315.0000, 315.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 04:34:13', '2026-11-01 04:34:13'),
(75, 77, 75, 75, 13.0000, 0.0000, 281.0000, 0.00, 281.0000, 281.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 04:34:53', '2026-11-01 04:34:53'),
(76, 79, 43, 43, 4.0000, 0.0000, 4928.0000, 0.00, 4928.0000, 4928.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:49:02', '2026-11-01 10:49:02'),
(77, 80, 46, 46, 6.0000, 0.0000, 4843.0000, 0.00, 4843.0000, 4843.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:49:46', '2026-11-01 10:49:46'),
(78, 81, 49, 49, 3.0000, 0.0000, 4551.0000, 0.00, 4551.0000, 4551.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:50:19', '2026-11-01 10:50:19'),
(79, 82, 52, 52, 5.0000, 0.0000, 4052.0000, 0.00, 4052.0000, 4052.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:50:48', '2026-11-01 10:50:48'),
(80, 83, 47, 47, 5.0000, 0.0000, 1006.0000, 0.00, 1006.0000, 1006.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:52:30', '2026-11-01 10:54:18'),
(81, 84, 50, 50, 7.0000, 0.0000, 955.0000, 0.00, 955.0000, 955.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:52:57', '2026-11-01 10:52:57'),
(82, 85, 53, 53, 5.0000, 0.0000, 829.0000, 0.00, 829.0000, 829.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-01 10:53:47', '2026-11-01 10:53:47'),
(83, 87, 35, 35, 24.0000, 0.0000, 40.0000, 0.00, 40.0000, 40.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-02 12:29:40', '2026-11-02 12:29:40'),
(84, 88, 37, 37, 23.0000, 0.0000, 62.0000, 0.00, 62.0000, 62.0000, 0.0000, NULL, NULL, NULL, 1.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-02 12:32:18', '2026-11-02 12:32:18'),
(85, 89, 39, 39, 34.0000, 0.0000, 146.0000, 0.00, 146.0000, 146.0000, 0.0000, NULL, NULL, NULL, 0.0000, 0.0000, 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, NULL, '2026-11-02 12:33:41', '2026-11-02 12:33:41');

-- --------------------------------------------------------

--
-- Table structure for table `reference_counts`
--

CREATE TABLE `reference_counts` (
  `id` int(10) UNSIGNED NOT NULL,
  `ref_type` varchar(191) NOT NULL,
  `ref_count` int(11) NOT NULL,
  `business_id` int(11) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `reference_counts`
--

INSERT INTO `reference_counts` (`id`, `ref_type`, `ref_count`, `business_id`, `created_at`, `updated_at`) VALUES
(1, 'contacts', 4, 1, '2026-10-29 19:22:21', '2026-11-02 03:14:01'),
(2, 'business_location', 1, 1, '2026-10-29 19:22:21', '2026-10-29 19:22:21'),
(3, 'draft', 1, 1, '2026-10-31 05:59:59', '2026-10-31 05:59:59'),
(4, 'expense', 1, 1, '2026-11-01 04:07:56', '2026-11-01 04:07:56'),
(5, 'sell_payment', 4, 1, '2026-11-01 04:07:56', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `res_product_modifier_sets`
--

CREATE TABLE `res_product_modifier_sets` (
  `modifier_set_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL COMMENT 'Table use to store the modifier sets applicable for a product'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `res_tables`
--

CREATE TABLE `res_tables` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `location_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `roles`
--

CREATE TABLE `roles` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `guard_name` varchar(191) NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `is_default` tinyint(1) NOT NULL DEFAULT 0,
  `is_service_staff` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `roles`
--

INSERT INTO `roles` (`id`, `name`, `guard_name`, `business_id`, `is_default`, `is_service_staff`, `created_at`, `updated_at`) VALUES
(1, 'Admin#1', 'web', 1, 1, 0, '2026-10-29 19:22:20', '2026-10-29 19:22:20'),
(2, 'Cashier#1', 'web', 1, 0, 0, '2026-10-29 19:22:20', '2026-10-29 19:22:20');

-- --------------------------------------------------------

--
-- Table structure for table `role_has_permissions`
--

CREATE TABLE `role_has_permissions` (
  `permission_id` int(10) UNSIGNED NOT NULL,
  `role_id` int(10) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `role_has_permissions`
--

INSERT INTO `role_has_permissions` (`permission_id`, `role_id`) VALUES
(25, 2),
(26, 2),
(48, 2),
(49, 2),
(50, 2),
(51, 2),
(80, 2);

-- --------------------------------------------------------

--
-- Table structure for table `selling_price_groups`
--

CREATE TABLE `selling_price_groups` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `selling_price_groups`
--

INSERT INTO `selling_price_groups` (`id`, `name`, `description`, `business_id`, `is_active`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 'Water Base Int. Sealer -White 18 Ltr', NULL, 1, 1, '2026-10-30 12:50:40', '2026-10-30 12:14:09', '2026-10-30 12:50:40');

-- --------------------------------------------------------

--
-- Table structure for table `sell_line_warranties`
--

CREATE TABLE `sell_line_warranties` (
  `sell_line_id` int(11) NOT NULL,
  `warranty_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `sessions`
--

CREATE TABLE `sessions` (
  `id` varchar(191) NOT NULL,
  `user_id` int(10) UNSIGNED DEFAULT NULL,
  `ip_address` varchar(45) DEFAULT NULL,
  `user_agent` text DEFAULT NULL,
  `payload` text NOT NULL,
  `last_activity` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stock_adjustments_temp`
--

CREATE TABLE `stock_adjustments_temp` (
  `id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `stock_adjustment_lines`
--

CREATE TABLE `stock_adjustment_lines` (
  `id` int(10) UNSIGNED NOT NULL,
  `transaction_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `variation_id` int(10) UNSIGNED NOT NULL,
  `quantity` decimal(22,4) NOT NULL,
  `secondary_unit_quantity` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `unit_price` decimal(22,4) DEFAULT NULL COMMENT 'Last purchase unit price',
  `removed_purchase_line` int(11) DEFAULT NULL,
  `lot_no_line_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `subscriptions`
--

CREATE TABLE `subscriptions` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `package_id` int(10) UNSIGNED NOT NULL,
  `start_date` date DEFAULT NULL,
  `trial_end_date` date DEFAULT NULL,
  `end_date` date DEFAULT NULL,
  `package_price` decimal(22,4) NOT NULL,
  `original_price` decimal(22,4) DEFAULT NULL,
  `coupon_code` varchar(191) DEFAULT NULL,
  `package_details` longtext NOT NULL,
  `created_id` int(10) UNSIGNED NOT NULL,
  `paid_via` varchar(191) DEFAULT NULL,
  `payment_transaction_id` varchar(191) DEFAULT NULL,
  `status` enum('approved','waiting','declined') NOT NULL DEFAULT 'waiting',
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `subscriptions`
--

INSERT INTO `subscriptions` (`id`, `business_id`, `package_id`, `start_date`, `trial_end_date`, `end_date`, `package_price`, `original_price`, `coupon_code`, `package_details`, `created_id`, `paid_via`, `payment_transaction_id`, `status`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 1, '2026-10-30', '2027-10-30', '2027-10-30', 2500.0000, 2500.0000, NULL, '{\"location_count\":\"1\",\"user_count\":\"0\",\"product_count\":\"0\",\"invoice_count\":\"0\",\"name\":\"Default\"}', 1, 'offline', NULL, 'approved', NULL, '2026-10-29 19:26:57', '2026-10-29 19:26:57');

-- --------------------------------------------------------

--
-- Table structure for table `superadmin_communicator_logs`
--

CREATE TABLE `superadmin_communicator_logs` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_ids` text DEFAULT NULL,
  `subject` varchar(191) DEFAULT NULL,
  `message` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `superadmin_coupons`
--

CREATE TABLE `superadmin_coupons` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `coupon_code` varchar(191) NOT NULL,
  `discount_type` varchar(191) NOT NULL,
  `discount` decimal(8,2) NOT NULL,
  `expiry_date` date DEFAULT NULL,
  `applied_on_packages` varchar(191) DEFAULT NULL,
  `applied_on_business` varchar(191) DEFAULT NULL,
  `is_active` tinyint(1) NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `superadmin_frontend_pages`
--

CREATE TABLE `superadmin_frontend_pages` (
  `id` int(10) UNSIGNED NOT NULL,
  `title` varchar(191) DEFAULT NULL,
  `slug` varchar(191) NOT NULL,
  `content` longtext NOT NULL,
  `is_shown` tinyint(1) NOT NULL,
  `menu_order` int(11) DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `system`
--

CREATE TABLE `system` (
  `id` int(10) UNSIGNED NOT NULL,
  `key` varchar(191) NOT NULL,
  `value` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `system`
--

INSERT INTO `system` (`id`, `key`, `value`) VALUES
(1, 'db_version', '7.0'),
(2, 'default_business_active_status', '1'),
(3, 'superadmin_version', '6.2'),
(4, 'app_currency_id', '134'),
(5, 'invoice_business_name', 'M/S ZARA TRADERS'),
(6, 'invoice_business_landmark', 'Landmark'),
(7, 'invoice_business_zip', 'Zip'),
(8, 'invoice_business_state', 'State'),
(9, 'invoice_business_city', 'City'),
(10, 'invoice_business_country', 'Country'),
(11, 'email', 'superadmin@example.com'),
(12, 'package_expiry_alert_days', '5'),
(13, 'enable_business_based_username', '0'),
(14, 'superadmin_register_tc', NULL),
(15, 'welcome_email_subject', NULL),
(16, 'welcome_email_body', NULL),
(17, 'additional_js', NULL),
(18, 'additional_css', NULL),
(19, 'offline_payment_details', NULL),
(20, 'superadmin_enable_register_tc', '0'),
(21, 'allow_email_settings_to_businesses', '0'),
(22, 'enable_new_business_registration_notification', '0'),
(23, 'enable_new_subscription_notification', '0'),
(24, 'enable_welcome_email', '0'),
(25, 'enable_offline_payment', '1');

-- --------------------------------------------------------

--
-- Table structure for table `tax_rates`
--

CREATE TABLE `tax_rates` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `amount` double(22,4) NOT NULL,
  `is_tax_group` tinyint(1) NOT NULL DEFAULT 0,
  `for_tax_group` tinyint(1) NOT NULL DEFAULT 0,
  `created_by` int(10) UNSIGNED NOT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `location_id` int(10) UNSIGNED DEFAULT NULL,
  `is_kitchen_order` tinyint(1) NOT NULL DEFAULT 0,
  `res_table_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'fields to restaurant module',
  `res_waiter_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'fields to restaurant module',
  `res_order_status` enum('received','cooked','served') DEFAULT NULL,
  `type` varchar(191) DEFAULT NULL,
  `sub_type` varchar(20) DEFAULT NULL,
  `status` varchar(191) NOT NULL,
  `sub_status` varchar(191) DEFAULT NULL,
  `is_quotation` tinyint(1) NOT NULL DEFAULT 0,
  `payment_status` enum('paid','due','partial') DEFAULT NULL,
  `adjustment_type` enum('normal','abnormal') DEFAULT NULL,
  `contact_id` int(11) UNSIGNED DEFAULT NULL,
  `customer_group_id` int(11) DEFAULT NULL COMMENT 'used to add customer group while selling',
  `invoice_no` varchar(191) DEFAULT NULL,
  `ref_no` varchar(191) DEFAULT NULL,
  `source` varchar(191) DEFAULT NULL,
  `subscription_no` varchar(191) DEFAULT NULL,
  `subscription_repeat_on` varchar(191) DEFAULT NULL,
  `transaction_date` datetime NOT NULL,
  `total_before_tax` decimal(22,4) NOT NULL DEFAULT 0.0000 COMMENT 'Total before the purchase/invoice tax, this includeds the indivisual product tax',
  `tax_id` int(10) UNSIGNED DEFAULT NULL,
  `tax_amount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `discount_type` enum('fixed','percentage') DEFAULT NULL,
  `discount_amount` decimal(22,4) DEFAULT 0.0000,
  `rp_redeemed` int(11) NOT NULL DEFAULT 0 COMMENT 'rp is the short form of reward points',
  `rp_redeemed_amount` decimal(22,4) NOT NULL DEFAULT 0.0000 COMMENT 'rp is the short form of reward points',
  `shipping_details` varchar(191) DEFAULT NULL,
  `shipping_address` text DEFAULT NULL,
  `delivery_date` datetime DEFAULT NULL,
  `shipping_status` varchar(191) DEFAULT NULL,
  `delivered_to` varchar(191) DEFAULT NULL,
  `delivery_person` bigint(20) DEFAULT NULL,
  `shipping_charges` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `shipping_custom_field_1` varchar(191) DEFAULT NULL,
  `shipping_custom_field_2` varchar(191) DEFAULT NULL,
  `shipping_custom_field_3` varchar(191) DEFAULT NULL,
  `shipping_custom_field_4` varchar(191) DEFAULT NULL,
  `shipping_custom_field_5` varchar(191) DEFAULT NULL,
  `additional_notes` text DEFAULT NULL,
  `staff_note` text DEFAULT NULL,
  `is_export` tinyint(1) NOT NULL DEFAULT 0,
  `export_custom_fields_info` longtext DEFAULT NULL,
  `round_off_amount` decimal(22,4) NOT NULL DEFAULT 0.0000 COMMENT 'Difference of rounded total and actual total',
  `additional_expense_key_1` varchar(191) DEFAULT NULL,
  `additional_expense_value_1` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `additional_expense_key_2` varchar(191) DEFAULT NULL,
  `additional_expense_value_2` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `additional_expense_key_3` varchar(191) DEFAULT NULL,
  `additional_expense_value_3` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `additional_expense_key_4` varchar(191) DEFAULT NULL,
  `additional_expense_value_4` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `final_total` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `expense_category_id` int(10) UNSIGNED DEFAULT NULL,
  `expense_sub_category_id` int(11) DEFAULT NULL,
  `expense_for` int(10) UNSIGNED DEFAULT NULL,
  `commission_agent` int(11) DEFAULT NULL,
  `document` varchar(191) DEFAULT NULL,
  `is_direct_sale` tinyint(1) NOT NULL DEFAULT 0,
  `is_suspend` tinyint(1) NOT NULL DEFAULT 0,
  `exchange_rate` decimal(20,3) NOT NULL DEFAULT 1.000,
  `total_amount_recovered` decimal(22,4) DEFAULT NULL COMMENT 'Used for stock adjustment.',
  `transfer_parent_id` int(11) DEFAULT NULL,
  `return_parent_id` int(11) DEFAULT NULL,
  `opening_stock_product_id` int(11) DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `purchase_requisition_ids` text DEFAULT NULL,
  `prefer_payment_method` varchar(191) DEFAULT NULL,
  `prefer_payment_account` int(11) DEFAULT NULL,
  `sales_order_ids` text DEFAULT NULL,
  `purchase_order_ids` text DEFAULT NULL,
  `custom_field_1` varchar(191) DEFAULT NULL,
  `custom_field_2` varchar(191) DEFAULT NULL,
  `custom_field_3` varchar(191) DEFAULT NULL,
  `custom_field_4` varchar(191) DEFAULT NULL,
  `import_batch` int(11) DEFAULT NULL,
  `import_time` datetime DEFAULT NULL,
  `types_of_service_id` int(11) DEFAULT NULL,
  `packing_charge` decimal(22,4) DEFAULT NULL,
  `packing_charge_type` enum('fixed','percent') DEFAULT NULL,
  `service_custom_field_1` text DEFAULT NULL,
  `service_custom_field_2` text DEFAULT NULL,
  `service_custom_field_3` text DEFAULT NULL,
  `service_custom_field_4` text DEFAULT NULL,
  `service_custom_field_5` text DEFAULT NULL,
  `service_custom_field_6` text DEFAULT NULL,
  `is_created_from_api` tinyint(1) NOT NULL DEFAULT 0,
  `rp_earned` int(11) NOT NULL DEFAULT 0 COMMENT 'rp is the short form of reward points',
  `order_addresses` text DEFAULT NULL,
  `is_recurring` tinyint(1) NOT NULL DEFAULT 0,
  `recur_interval` double(22,4) DEFAULT NULL,
  `recur_interval_type` enum('days','months','years') DEFAULT NULL,
  `recur_repetitions` int(11) DEFAULT NULL,
  `recur_stopped_on` datetime DEFAULT NULL,
  `recur_parent_id` int(11) DEFAULT NULL,
  `invoice_token` varchar(191) DEFAULT NULL,
  `pay_term_number` int(11) DEFAULT NULL,
  `pay_term_type` enum('days','months') DEFAULT NULL,
  `selling_price_group_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`id`, `business_id`, `location_id`, `is_kitchen_order`, `res_table_id`, `res_waiter_id`, `res_order_status`, `type`, `sub_type`, `status`, `sub_status`, `is_quotation`, `payment_status`, `adjustment_type`, `contact_id`, `customer_group_id`, `invoice_no`, `ref_no`, `source`, `subscription_no`, `subscription_repeat_on`, `transaction_date`, `total_before_tax`, `tax_id`, `tax_amount`, `discount_type`, `discount_amount`, `rp_redeemed`, `rp_redeemed_amount`, `shipping_details`, `shipping_address`, `delivery_date`, `shipping_status`, `delivered_to`, `delivery_person`, `shipping_charges`, `shipping_custom_field_1`, `shipping_custom_field_2`, `shipping_custom_field_3`, `shipping_custom_field_4`, `shipping_custom_field_5`, `additional_notes`, `staff_note`, `is_export`, `export_custom_fields_info`, `round_off_amount`, `additional_expense_key_1`, `additional_expense_value_1`, `additional_expense_key_2`, `additional_expense_value_2`, `additional_expense_key_3`, `additional_expense_value_3`, `additional_expense_key_4`, `additional_expense_value_4`, `final_total`, `expense_category_id`, `expense_sub_category_id`, `expense_for`, `commission_agent`, `document`, `is_direct_sale`, `is_suspend`, `exchange_rate`, `total_amount_recovered`, `transfer_parent_id`, `return_parent_id`, `opening_stock_product_id`, `created_by`, `purchase_requisition_ids`, `prefer_payment_method`, `prefer_payment_account`, `sales_order_ids`, `purchase_order_ids`, `custom_field_1`, `custom_field_2`, `custom_field_3`, `custom_field_4`, `import_batch`, `import_time`, `types_of_service_id`, `packing_charge`, `packing_charge_type`, `service_custom_field_1`, `service_custom_field_2`, `service_custom_field_3`, `service_custom_field_4`, `service_custom_field_5`, `service_custom_field_6`, `is_created_from_api`, `rp_earned`, `order_addresses`, `is_recurring`, `recur_interval`, `recur_interval_type`, `recur_repetitions`, `recur_stopped_on`, `recur_parent_id`, `invoice_token`, `pay_term_number`, `pay_term_type`, `selling_price_group_id`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 18:02:00', 3228.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 12912.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 1, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 12:03:06', '2026-10-30 12:03:06'),
(2, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 19:19:00', 34515.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 34515.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 4, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:19:58', '2026-10-30 13:35:13'),
(3, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 19:33:00', 699.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 7689.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 2, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:34:05', '2026-10-30 13:34:05'),
(4, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 19:34:00', 237.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2844.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 3, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:34:29', '2026-10-30 13:34:29'),
(5, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 19:39:00', 878.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 7902.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 5, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:39:09', '2026-10-30 13:39:09'),
(6, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 19:43:00', 237.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4266.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 6, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:43:03', '2026-10-30 13:43:03'),
(7, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-01-01 19:46:20', 1788.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 8940.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 7, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:46:20', '2026-10-30 13:46:20'),
(8, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 19:48:00', 416.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2080.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 8, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-30 13:48:59', '2026-10-30 13:48:59'),
(9, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:10:00', 1557.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 18684.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 9, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:10:18', '2026-10-31 03:10:18'),
(10, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:14:00', 360.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3240.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 10, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:14:56', '2026-10-31 03:14:56'),
(11, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:17:00', 1557.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1557.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 11, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:17:40', '2026-10-31 03:17:40'),
(12, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:20:00', 360.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4320.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 12, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:20:04', '2026-10-31 03:20:04'),
(13, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:23:00', 1969.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 5907.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 13, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:23:15', '2026-10-31 03:23:15'),
(14, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:25:00', 435.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3915.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 14, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:25:02', '2026-10-31 03:25:02'),
(15, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:28:00', 124.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2604.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 15, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:28:11', '2026-10-31 03:28:11'),
(16, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:32:00', 3123.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 15615.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 16, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:32:12', '2026-10-31 03:32:12'),
(17, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:42:00', 1680.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 6720.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 17, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:42:50', '2026-10-31 03:42:50'),
(18, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:45:00', 475.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1425.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 18, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:45:50', '2026-10-31 03:45:50'),
(19, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:51:00', 1570.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 9420.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 19, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:51:10', '2026-10-31 03:51:10'),
(20, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:52:00', 5256.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 5256.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 20, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:52:59', '2026-11-02 12:35:02'),
(21, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 09:58:00', 5200.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 10400.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 21, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 03:58:53', '2026-10-31 03:58:53'),
(22, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 10:00:00', 1096.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4384.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 22, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 04:00:57', '2026-10-31 04:00:57'),
(23, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 10:05:00', 1349.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2698.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 23, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 04:05:05', '2026-10-31 04:05:05'),
(24, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 10:48:00', 390.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 780.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 24, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 04:48:16', '2026-10-31 04:48:16'),
(25, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 10:54:00', 125.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 500.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 25, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 04:54:21', '2026-10-31 04:54:21'),
(26, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 10:59:00', 125.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1500.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 26, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 04:59:23', '2026-10-31 04:59:23'),
(27, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:00:00', 125.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3625.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 27, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:00:47', '2026-10-31 05:00:47'),
(28, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:02:00', 125.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3000.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 28, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:01:59', '2026-10-31 05:01:59'),
(29, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:03:00', 125.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4750.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 29, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:03:39', '2026-10-31 05:03:39'),
(30, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:05:00', 125.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 500.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 30, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:05:26', '2026-10-31 05:05:26'),
(31, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:14:00', 23.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 621.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 31, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:14:19', '2026-10-31 05:14:19'),
(32, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:20:00', 23.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 9085.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 32, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:20:30', '2026-10-31 05:20:30'),
(33, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:28:00', 1650.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1650.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 33, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:28:09', '2026-11-02 12:28:54'),
(34, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:31:00', 30.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1140.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 34, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:31:23', '2026-10-31 05:31:23'),
(35, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:43:00', 2660.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2660.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 38, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:43:08', '2026-11-02 12:32:55'),
(36, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:50:00', 28.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 196.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 40, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:50:40', '2026-10-31 05:50:40'),
(37, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:52:00', 47.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1504.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 41, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 05:52:56', '2026-10-31 05:52:56'),
(38, 1, 1, 0, NULL, NULL, NULL, 'sell', NULL, 'draft', 'quotation', 1, NULL, NULL, 1, NULL, '2026/0001', '', NULL, NULL, NULL, '2026-10-31 11:59:59', 2750.0000, NULL, 0.0000, 'percentage', 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2750.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, 1.0000, 'days', 0, NULL, NULL, NULL, NULL, NULL, 0, '2026-10-31 05:59:59', '2026-10-31 05:59:59'),
(40, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:34:00', 9600.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 57600.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 55, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:34:47', '2026-10-31 11:34:47'),
(41, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:37:00', 1953.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 23436.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 56, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:37:12', '2026-10-31 11:37:12'),
(42, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:40:00', 9138.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 27414.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 58, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:40:47', '2026-10-31 11:40:47'),
(43, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:42:00', 1869.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 14952.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 59, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:42:45', '2026-10-31 11:42:45'),
(44, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:45:00', 8487.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 33948.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 61, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:45:19', '2026-10-31 11:45:19'),
(45, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:46:00', 1698.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 11886.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 62, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:46:44', '2026-10-31 11:46:44'),
(46, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:53:00', 7632.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 30528.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 64, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:53:12', '2026-10-31 11:53:12'),
(47, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 17:55:00', 1539.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 9234.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 65, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 11:55:06', '2026-10-31 11:55:06'),
(48, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:01:00', 6437.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 45059.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 67, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:01:25', '2026-10-31 12:01:25'),
(49, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:04:00', 1402.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 7010.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 68, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:04:25', '2026-10-31 12:04:25'),
(50, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:09:00', 6050.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 42350.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 70, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:09:08', '2026-10-31 12:09:08'),
(51, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:12:00', 1284.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3852.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 71, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:12:11', '2026-10-31 12:12:11'),
(52, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:16:00', 5787.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 17361.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 73, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:17:00', '2026-10-31 12:17:00'),
(53, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:19:00', 1227.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3681.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 74, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:19:25', '2026-10-31 12:19:25'),
(54, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:23:00', 5377.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 26885.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 76, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:23:35', '2026-10-31 12:23:35'),
(55, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 18:25:00', 1091.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2182.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 77, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 12:26:14', '2026-10-31 12:26:14'),
(56, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-10-31 08:39:00', 404.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4040.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 78, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 02:39:11', '2026-11-01 02:39:11'),
(57, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:06:00', 1553.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3106.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 79, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:06:24', '2026-11-01 03:06:24'),
(58, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:08:00', 369.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4428.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 80, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:08:16', '2026-11-01 03:08:16'),
(59, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:09:00', 1456.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2912.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 81, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:09:45', '2026-11-01 03:09:45'),
(60, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:13:00', 355.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2840.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 82, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:13:39', '2026-11-01 03:13:39'),
(61, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:14:00', 1325.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3975.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 83, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:14:56', '2026-11-01 03:14:56'),
(62, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:16:00', 312.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4368.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 84, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:16:31', '2026-11-01 03:16:31'),
(63, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:32:00', 133.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 798.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 88, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:32:14', '2026-11-01 03:32:14'),
(64, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:33:00', 242.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1452.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 89, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:33:44', '2026-11-01 03:33:44'),
(65, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:40:00', 21.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1050.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 90, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:40:14', '2026-11-01 03:40:14'),
(66, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:42:00', 30.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1500.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 91, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:42:19', '2026-11-01 03:42:19'),
(67, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:55:00', 13.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 572.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 92, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:55:59', '2026-11-01 03:55:59'),
(68, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:58:00', 25.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 725.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 93, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:58:12', '2026-11-01 03:58:12'),
(69, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:59:00', 80.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 80.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 86, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:59:02', '2026-11-01 03:59:02'),
(70, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 09:59:00', 90.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 90.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 87, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 03:59:23', '2026-11-01 03:59:23'),
(71, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:01:00', 91.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1365.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 94, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:02:01', '2026-11-01 04:02:01');
INSERT INTO `transactions` (`id`, `business_id`, `location_id`, `is_kitchen_order`, `res_table_id`, `res_waiter_id`, `res_order_status`, `type`, `sub_type`, `status`, `sub_status`, `is_quotation`, `payment_status`, `adjustment_type`, `contact_id`, `customer_group_id`, `invoice_no`, `ref_no`, `source`, `subscription_no`, `subscription_repeat_on`, `transaction_date`, `total_before_tax`, `tax_id`, `tax_amount`, `discount_type`, `discount_amount`, `rp_redeemed`, `rp_redeemed_amount`, `shipping_details`, `shipping_address`, `delivery_date`, `shipping_status`, `delivered_to`, `delivery_person`, `shipping_charges`, `shipping_custom_field_1`, `shipping_custom_field_2`, `shipping_custom_field_3`, `shipping_custom_field_4`, `shipping_custom_field_5`, `additional_notes`, `staff_note`, `is_export`, `export_custom_fields_info`, `round_off_amount`, `additional_expense_key_1`, `additional_expense_value_1`, `additional_expense_key_2`, `additional_expense_value_2`, `additional_expense_key_3`, `additional_expense_value_3`, `additional_expense_key_4`, `additional_expense_value_4`, `final_total`, `expense_category_id`, `expense_sub_category_id`, `expense_for`, `commission_agent`, `document`, `is_direct_sale`, `is_suspend`, `exchange_rate`, `total_amount_recovered`, `transfer_parent_id`, `return_parent_id`, `opening_stock_product_id`, `created_by`, `purchase_requisition_ids`, `prefer_payment_method`, `prefer_payment_account`, `sales_order_ids`, `purchase_order_ids`, `custom_field_1`, `custom_field_2`, `custom_field_3`, `custom_field_4`, `import_batch`, `import_time`, `types_of_service_id`, `packing_charge`, `packing_charge_type`, `service_custom_field_1`, `service_custom_field_2`, `service_custom_field_3`, `service_custom_field_4`, `service_custom_field_5`, `service_custom_field_6`, `is_created_from_api`, `rp_earned`, `order_addresses`, `is_recurring`, `recur_interval`, `recur_interval_type`, `recur_repetitions`, `recur_stopped_on`, `recur_parent_id`, `invoice_token`, `pay_term_number`, `pay_term_type`, `selling_price_group_id`, `created_at`, `updated_at`) VALUES
(72, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:05:00', 228.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 6840.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 96, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:05:37', '2026-11-01 04:05:37'),
(73, 1, 1, 0, NULL, NULL, NULL, 'expense', NULL, 'final', NULL, 0, 'paid', NULL, NULL, NULL, NULL, 'EP2026/0001', NULL, NULL, NULL, '2026-11-01 10:06:00', 50.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, 'Breakfast', NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 50.0000, NULL, NULL, 1, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:07:56', '2026-11-01 04:07:56'),
(74, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:32:00', 372.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3720.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 66, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:32:32', '2026-11-01 04:32:32'),
(75, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:33:00', 334.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3340.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 69, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:33:17', '2026-11-01 04:33:17'),
(76, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:34:00', 315.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 2835.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 72, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:34:13', '2026-11-01 04:34:13'),
(77, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:34:00', 281.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3653.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 75, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 04:34:53', '2026-11-01 04:34:53'),
(78, 1, 1, 0, NULL, NULL, NULL, 'sell', NULL, 'final', NULL, 0, 'paid', NULL, 1, NULL, '0001', '', NULL, NULL, NULL, '2026-11-01 12:37:39', 100.0000, NULL, 0.0000, 'percentage', 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 100.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, 1.0000, 'days', 0, NULL, NULL, NULL, NULL, NULL, 0, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(79, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:49:00', 4928.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 19712.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 43, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:49:02', '2026-11-01 10:49:02'),
(80, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:49:00', 4843.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 29058.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 46, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:49:46', '2026-11-01 10:49:46'),
(81, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:50:00', 4551.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 13653.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 49, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:50:19', '2026-11-01 10:50:19'),
(82, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:50:00', 4052.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 20260.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 52, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:50:48', '2026-11-01 10:50:48'),
(83, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:52:00', 5030.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 5030.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 47, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:52:30', '2026-11-01 10:54:18'),
(84, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:52:00', 955.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 6685.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 50, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:52:57', '2026-11-01 10:52:57'),
(85, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 16:53:00', 829.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4145.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 53, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:53:47', '2026-11-01 10:53:47'),
(86, 1, 1, 0, NULL, NULL, NULL, 'sell', NULL, 'final', NULL, 0, 'due', NULL, 4, NULL, '0002', '', NULL, NULL, NULL, '2026-11-02 09:14:35', 14029.0000, NULL, 0.0000, 'fixed', 1400.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 12629.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, NULL, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, 1.0000, 'days', 0, NULL, NULL, NULL, NULL, NULL, 0, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(87, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 18:29:00', 40.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 960.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 35, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 12:29:40', '2026-11-02 12:29:40'),
(88, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 18:32:00', 62.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 1426.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 37, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 12:32:18', '2026-11-02 12:32:18'),
(89, 1, 1, 0, NULL, NULL, NULL, 'opening_stock', NULL, 'received', NULL, 0, 'paid', NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 18:33:00', 146.0000, NULL, 0.0000, NULL, 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 4964.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, 39, 1, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-02 12:33:41', '2026-11-02 12:33:41'),
(90, 1, 1, 0, NULL, NULL, NULL, 'sell', NULL, 'final', NULL, 0, 'paid', NULL, 1, NULL, '0003', '', NULL, NULL, NULL, '2026-12-15 21:15:35', 3200.0000, NULL, 0.0000, 'percentage', 0.0000, 0, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, NULL, 0.0000, 3200.0000, NULL, NULL, NULL, NULL, NULL, 0, 0, 1.000, NULL, NULL, NULL, NULL, 2, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0.0000, NULL, NULL, NULL, NULL, NULL, NULL, NULL, 0, 0, NULL, 0, 1.0000, 'days', 0, NULL, NULL, NULL, NULL, NULL, 0, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `transaction_payments`
--

CREATE TABLE `transaction_payments` (
  `id` int(10) UNSIGNED NOT NULL,
  `transaction_id` int(11) UNSIGNED DEFAULT NULL,
  `business_id` int(11) DEFAULT NULL,
  `is_return` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Used during sales to return the change',
  `amount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `method` varchar(191) DEFAULT NULL,
  `payment_type` varchar(191) DEFAULT NULL,
  `transaction_no` varchar(191) DEFAULT NULL,
  `card_transaction_number` varchar(191) DEFAULT NULL,
  `card_number` varchar(191) DEFAULT NULL,
  `card_type` varchar(191) DEFAULT NULL,
  `card_holder_name` varchar(191) DEFAULT NULL,
  `card_month` varchar(191) DEFAULT NULL,
  `card_year` varchar(191) DEFAULT NULL,
  `card_security` varchar(5) DEFAULT NULL,
  `cheque_number` varchar(191) DEFAULT NULL,
  `bank_account_number` varchar(191) DEFAULT NULL,
  `paid_on` datetime DEFAULT NULL,
  `created_by` int(11) DEFAULT NULL,
  `paid_through_link` tinyint(1) NOT NULL DEFAULT 0,
  `gateway` varchar(191) DEFAULT NULL,
  `is_advance` tinyint(1) NOT NULL DEFAULT 0,
  `payment_for` int(11) DEFAULT NULL COMMENT 'stores the contact id',
  `parent_id` int(11) DEFAULT NULL,
  `note` varchar(191) DEFAULT NULL,
  `document` varchar(191) DEFAULT NULL,
  `payment_ref_no` varchar(191) DEFAULT NULL,
  `account_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transaction_payments`
--

INSERT INTO `transaction_payments` (`id`, `transaction_id`, `business_id`, `is_return`, `amount`, `method`, `payment_type`, `transaction_no`, `card_transaction_number`, `card_number`, `card_type`, `card_holder_name`, `card_month`, `card_year`, `card_security`, `cheque_number`, `bank_account_number`, `paid_on`, `created_by`, `paid_through_link`, `gateway`, `is_advance`, `payment_for`, `parent_id`, `note`, `document`, `payment_ref_no`, `account_id`, `created_at`, `updated_at`) VALUES
(1, 73, 1, 0, 50.0000, 'cash', NULL, NULL, NULL, NULL, 'credit', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 10:06:00', 1, 0, NULL, 0, NULL, NULL, NULL, NULL, 'SP2026/0001', NULL, '2026-11-01 04:07:56', '2026-11-01 04:07:56'),
(2, 78, 1, 0, 500.0000, 'cash', NULL, NULL, NULL, NULL, 'credit', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 12:37:39', 1, 0, NULL, 0, 1, NULL, NULL, NULL, 'SP2026/0002', 1, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(3, 78, 1, 1, 400.0000, 'cash', NULL, NULL, NULL, NULL, 'credit', NULL, NULL, NULL, NULL, NULL, NULL, '2026-11-01 12:37:39', 1, 0, NULL, 0, 1, NULL, NULL, NULL, 'SP2026/0003', NULL, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(4, 90, 1, 0, 3200.0000, 'cash', NULL, NULL, NULL, NULL, 'credit', NULL, NULL, NULL, NULL, NULL, NULL, '2026-12-15 21:15:35', 2, 0, NULL, 0, 1, NULL, NULL, NULL, 'SP2026/0004', 1, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `transaction_sell_lines`
--

CREATE TABLE `transaction_sell_lines` (
  `id` int(10) UNSIGNED NOT NULL,
  `transaction_id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `variation_id` int(10) UNSIGNED NOT NULL,
  `quantity` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `secondary_unit_quantity` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `quantity_returned` decimal(20,4) NOT NULL DEFAULT 0.0000,
  `unit_price_before_discount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `unit_price` decimal(22,4) DEFAULT NULL COMMENT 'Sell price excluding tax',
  `line_discount_type` enum('fixed','percentage') DEFAULT NULL,
  `line_discount_amount` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `unit_price_inc_tax` decimal(22,4) DEFAULT NULL COMMENT 'Sell price including tax',
  `item_tax` decimal(22,4) NOT NULL COMMENT 'Tax for one quantity',
  `tax_id` int(10) UNSIGNED DEFAULT NULL,
  `discount_id` int(11) DEFAULT NULL,
  `lot_no_line_id` int(11) DEFAULT NULL,
  `sell_line_note` text DEFAULT NULL,
  `so_line_id` int(11) DEFAULT NULL,
  `so_quantity_invoiced` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `res_service_staff_id` int(11) DEFAULT NULL,
  `res_line_order_status` varchar(191) DEFAULT NULL,
  `parent_sell_line_id` int(11) DEFAULT NULL,
  `children_type` varchar(191) NOT NULL DEFAULT '' COMMENT 'Type of children for the parent, like modifier or combo',
  `sub_unit_id` int(11) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transaction_sell_lines`
--

INSERT INTO `transaction_sell_lines` (`id`, `transaction_id`, `product_id`, `variation_id`, `quantity`, `secondary_unit_quantity`, `quantity_returned`, `unit_price_before_discount`, `unit_price`, `line_discount_type`, `line_discount_amount`, `unit_price_inc_tax`, `item_tax`, `tax_id`, `discount_id`, `lot_no_line_id`, `sell_line_note`, `so_line_id`, `so_quantity_invoiced`, `res_service_staff_id`, `res_line_order_status`, `parent_sell_line_id`, `children_type`, `sub_unit_id`, `created_at`, `updated_at`) VALUES
(1, 38, 13, 13, 1.0000, 0.0000, 0.0000, 2750.0000, 2750.0000, 'fixed', 0.0000, 2750.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-10-31 05:59:59', '2026-10-31 05:59:59'),
(2, 78, 37, 37, 1.0000, 0.0000, 0.0000, 100.0000, 100.0000, 'fixed', 0.0000, 100.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-11-01 06:37:39', '2026-11-01 06:37:39'),
(3, 86, 4, 4, 2.0000, 0.0000, 0.0000, 4600.0000, 4600.0000, 'fixed', 0.0000, 4600.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(4, 86, 2, 2, 1.0000, 0.0000, 0.0000, 699.0000, 699.0000, 'fixed', 0.0000, 699.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(5, 86, 1, 1, 1.0000, 0.0000, 0.0000, 3600.0000, 3250.0000, 'fixed', 350.0000, 3250.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(6, 86, 5, 5, 1.0000, 0.0000, 0.0000, 1100.0000, 880.0000, 'fixed', 220.0000, 880.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(7, 90, 23, 23, 2.0000, 0.0000, 0.0000, 1600.0000, 1600.0000, 'fixed', 0.0000, 1600.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-12-15 15:15:35', '2026-12-15 15:15:35'),
(8, 90, 42, 42, 10.0000, 0.0000, 0.0000, 0.0000, 0.0000, 'fixed', 0.0000, 0.0000, 0.0000, NULL, NULL, NULL, '', NULL, 0.0000, NULL, NULL, NULL, '', NULL, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `transaction_sell_lines_purchase_lines`
--

CREATE TABLE `transaction_sell_lines_purchase_lines` (
  `id` bigint(20) NOT NULL,
  `sell_line_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'id from transaction_sell_lines',
  `stock_adjustment_line_id` int(10) UNSIGNED DEFAULT NULL COMMENT 'id from stock_adjustment_lines',
  `purchase_line_id` int(10) UNSIGNED NOT NULL COMMENT 'id from purchase_lines',
  `quantity` decimal(22,4) NOT NULL,
  `qty_returned` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `transaction_sell_lines_purchase_lines`
--

INSERT INTO `transaction_sell_lines_purchase_lines` (`id`, `sell_line_id`, `stock_adjustment_line_id`, `purchase_line_id`, `quantity`, `qty_returned`, `created_at`, `updated_at`) VALUES
(1, 2, NULL, 84, 1.0000, 0.0000, '2026-11-01 06:37:39', '2026-11-02 12:32:18'),
(2, 3, NULL, 2, 2.0000, 0.0000, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(3, 4, NULL, 3, 1.0000, 0.0000, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(4, 5, NULL, 1, 1.0000, 0.0000, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(5, 6, NULL, 5, 1.0000, 0.0000, '2026-11-02 03:14:35', '2026-11-02 03:14:35'),
(6, 7, NULL, 23, 2.0000, 0.0000, '2026-12-15 15:15:35', '2026-12-15 15:15:35'),
(7, 8, NULL, 0, 10.0000, 0.0000, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `types_of_services`
--

CREATE TABLE `types_of_services` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `description` text DEFAULT NULL,
  `business_id` int(11) NOT NULL,
  `location_price_group` text DEFAULT NULL,
  `packing_charge` decimal(22,4) DEFAULT NULL,
  `packing_charge_type` enum('fixed','percent') DEFAULT NULL,
  `enable_custom_fields` tinyint(1) NOT NULL DEFAULT 0,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `units`
--

CREATE TABLE `units` (
  `id` int(10) UNSIGNED NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `actual_name` varchar(191) NOT NULL,
  `short_name` varchar(191) NOT NULL,
  `allow_decimal` tinyint(1) NOT NULL,
  `base_unit_id` int(11) DEFAULT NULL,
  `base_unit_multiplier` decimal(20,4) DEFAULT NULL,
  `created_by` int(10) UNSIGNED NOT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `units`
--

INSERT INTO `units` (`id`, `business_id`, `actual_name`, `short_name`, `allow_decimal`, `base_unit_id`, `base_unit_multiplier`, `created_by`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 1, 'Pieces', 'Pc(s)', 0, NULL, NULL, 1, '2026-10-30 12:09:18', '2026-10-29 19:22:21', '2026-10-30 12:09:18'),
(2, 1, '18L', '4', 0, NULL, NULL, 1, '2026-10-30 12:37:53', '2026-10-30 11:51:05', '2026-10-30 12:37:53'),
(3, 1, '18L', '3600', 0, NULL, NULL, 1, '2026-10-30 12:09:44', '2026-10-30 11:55:46', '2026-10-30 12:09:44'),
(4, 1, '18L', 'Drum', 0, NULL, NULL, 1, NULL, '2026-10-30 12:11:02', '2026-10-30 12:11:02'),
(5, 1, '3.64', 'Gallon', 0, NULL, NULL, 1, NULL, '2026-10-30 12:11:41', '2026-10-30 12:11:41'),
(6, 1, '0.91 L', 'Ltr', 0, NULL, NULL, 1, NULL, '2026-10-30 12:12:56', '2026-10-30 12:12:56'),
(7, 1, '25kg', 'KG', 0, NULL, NULL, 1, NULL, '2026-10-30 12:13:35', '2026-10-30 12:13:35'),
(8, 1, 'Gallon', '5KG', 0, NULL, NULL, 1, NULL, '2026-10-30 13:48:02', '2026-10-30 13:48:02'),
(9, 1, '200ml', '200ml', 0, NULL, NULL, 1, NULL, '2026-10-31 03:12:08', '2026-10-31 03:12:08'),
(10, 1, 'Drum', '40kg', 0, NULL, NULL, 1, NULL, '2026-10-31 03:30:17', '2026-10-31 03:30:17'),
(11, 1, 'Drum', '20kg', 0, NULL, NULL, 1, NULL, '2026-10-31 03:40:32', '2026-10-31 03:40:32'),
(12, 1, 'Bottle', '400ml', 0, NULL, NULL, 1, NULL, '2026-10-31 04:52:41', '2026-10-31 04:52:41'),
(13, 1, 'PCS', 'pcs', 0, NULL, NULL, 1, NULL, '2026-10-31 05:08:58', '2026-10-31 05:08:58'),
(14, 1, 'kg', 'kg', 0, NULL, NULL, 1, NULL, '2026-11-01 03:35:27', '2026-11-01 03:35:27'),
(15, 1, '.45', '.45', 0, NULL, NULL, 1, NULL, '2026-11-01 05:39:26', '2026-11-01 05:39:26'),
(16, 1, '0.45', '0.45', 0, NULL, NULL, 1, NULL, '2026-11-01 05:47:14', '2026-11-01 05:47:14');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_type` varchar(191) NOT NULL DEFAULT 'user',
  `surname` char(10) DEFAULT NULL,
  `first_name` varchar(191) NOT NULL,
  `last_name` varchar(191) DEFAULT NULL,
  `username` varchar(191) DEFAULT NULL,
  `email` varchar(191) DEFAULT NULL,
  `password` varchar(191) DEFAULT NULL,
  `language` char(7) NOT NULL DEFAULT 'en',
  `contact_no` char(15) DEFAULT NULL,
  `address` text DEFAULT NULL,
  `remember_token` varchar(100) DEFAULT NULL,
  `business_id` int(10) UNSIGNED DEFAULT NULL,
  `available_at` datetime DEFAULT NULL COMMENT 'Service staff avilable at. Calculated from product preparation_time_in_minutes',
  `paused_at` datetime DEFAULT NULL COMMENT 'Service staff available time paused at, Will be nulled on resume.',
  `max_sales_discount_percent` decimal(5,2) DEFAULT NULL,
  `allow_login` tinyint(1) NOT NULL DEFAULT 1,
  `status` enum('active','inactive','terminated') NOT NULL DEFAULT 'active',
  `is_enable_service_staff_pin` tinyint(1) NOT NULL DEFAULT 0,
  `service_staff_pin` text DEFAULT NULL,
  `crm_contact_id` int(10) UNSIGNED DEFAULT NULL,
  `is_cmmsn_agnt` tinyint(1) NOT NULL DEFAULT 0,
  `cmmsn_percent` decimal(4,2) NOT NULL DEFAULT 0.00,
  `selected_contacts` tinyint(1) NOT NULL DEFAULT 0,
  `dob` date DEFAULT NULL,
  `gender` varchar(191) DEFAULT NULL,
  `marital_status` enum('married','unmarried','divorced') DEFAULT NULL,
  `blood_group` char(10) DEFAULT NULL,
  `contact_number` char(20) DEFAULT NULL,
  `alt_number` varchar(191) DEFAULT NULL,
  `family_number` varchar(191) DEFAULT NULL,
  `fb_link` varchar(191) DEFAULT NULL,
  `twitter_link` varchar(191) DEFAULT NULL,
  `social_media_1` varchar(191) DEFAULT NULL,
  `social_media_2` varchar(191) DEFAULT NULL,
  `permanent_address` text DEFAULT NULL,
  `current_address` text DEFAULT NULL,
  `guardian_name` varchar(191) DEFAULT NULL,
  `custom_field_1` varchar(191) DEFAULT NULL,
  `custom_field_2` varchar(191) DEFAULT NULL,
  `custom_field_3` varchar(191) DEFAULT NULL,
  `custom_field_4` varchar(191) DEFAULT NULL,
  `bank_details` longtext DEFAULT NULL,
  `id_proof_name` varchar(191) DEFAULT NULL,
  `id_proof_number` varchar(191) DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `user_type`, `surname`, `first_name`, `last_name`, `username`, `email`, `password`, `language`, `contact_no`, `address`, `remember_token`, `business_id`, `available_at`, `paused_at`, `max_sales_discount_percent`, `allow_login`, `status`, `is_enable_service_staff_pin`, `service_staff_pin`, `crm_contact_id`, `is_cmmsn_agnt`, `cmmsn_percent`, `selected_contacts`, `dob`, `gender`, `marital_status`, `blood_group`, `contact_number`, `alt_number`, `family_number`, `fb_link`, `twitter_link`, `social_media_1`, `social_media_2`, `permanent_address`, `current_address`, `guardian_name`, `custom_field_1`, `custom_field_2`, `custom_field_3`, `custom_field_4`, `bank_details`, `id_proof_name`, `id_proof_number`, `deleted_at`, `created_at`, `updated_at`) VALUES
(1, 'user', NULL, 'JAHANGIR', 'REZA', 'admin', 'jahangirreza.jr@gmail.com', '$2y$10$hVmCl0u4lU.DvR5.efQ3VeBlzTilXobJ7HQFet4fsT/dT9BFia30q', 'en', NULL, NULL, NULL, 1, NULL, NULL, NULL, 1, 'active', 0, NULL, NULL, 0, 0.00, 0, '1995-12-11', 'male', 'married', 'A+', '01754885444', '01923817560', NULL, NULL, NULL, NULL, NULL, 'Rainbow Paints, Exclusive Showroom, College More, Bholahat-6330, Chapainawabgonj', NULL, NULL, NULL, NULL, NULL, NULL, '{\"account_holder_name\":null,\"account_number\":null,\"bank_name\":null,\"bank_code\":null,\"branch\":null,\"tax_payer_id\":null}', NULL, NULL, NULL, '2026-10-29 19:22:20', '2026-10-30 11:05:05'),
(2, 'user', NULL, 'Md. Tanvir Ahmed', 'Shaikat', 'superadmin', 'tanvirshaikat40@gmail.com', '$2y$10$fx3TD/4TkaMcpQ7lgP3CLuMDSVEsHOnkMMQUo.9NcJnNH07yNZA9O', 'en', NULL, NULL, NULL, 1, NULL, NULL, NULL, 1, 'active', 0, NULL, NULL, 0, 0.00, 0, NULL, NULL, NULL, NULL, '01577196621', NULL, NULL, NULL, NULL, NULL, NULL, '39 Rnd Road, Lalbagh', NULL, NULL, NULL, NULL, NULL, NULL, '{\"account_holder_name\":null,\"account_number\":null,\"bank_name\":null,\"bank_code\":null,\"branch\":null,\"tax_payer_id\":null}', NULL, NULL, NULL, '2026-10-29 19:57:43', '2026-10-29 19:57:43');

-- --------------------------------------------------------

--
-- Table structure for table `user_contact_access`
--

CREATE TABLE `user_contact_access` (
  `id` int(10) UNSIGNED NOT NULL,
  `user_id` int(11) NOT NULL,
  `contact_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `variations`
--

CREATE TABLE `variations` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `sub_sku` varchar(191) DEFAULT NULL,
  `product_variation_id` int(10) UNSIGNED NOT NULL,
  `variation_value_id` int(11) DEFAULT NULL,
  `default_purchase_price` decimal(22,4) DEFAULT NULL,
  `dpp_inc_tax` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `profit_percent` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `default_sell_price` decimal(22,4) DEFAULT NULL,
  `sell_price_inc_tax` decimal(22,4) DEFAULT NULL COMMENT 'Sell price including tax',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL,
  `deleted_at` timestamp NULL DEFAULT NULL,
  `combo_variations` text DEFAULT NULL COMMENT 'Contains the combo variation details'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `variations`
--

INSERT INTO `variations` (`id`, `name`, `product_id`, `sub_sku`, `product_variation_id`, `variation_value_id`, `default_purchase_price`, `dpp_inc_tax`, `profit_percent`, `default_sell_price`, `sell_price_inc_tax`, `created_at`, `updated_at`, `deleted_at`, `combo_variations`) VALUES
(1, 'DUMMY', 1, '844421', 1, NULL, 3228.0000, 3228.0000, 11.5200, 3600.0000, 3600.0000, '2026-10-30 11:53:35', '2026-10-30 13:27:12', NULL, '[]'),
(2, 'DUMMY', 2, '844422', 2, NULL, 699.0000, 699.0000, 0.0000, 699.0000, 699.0000, '2026-10-30 12:26:54', '2026-10-30 13:23:36', NULL, '[]'),
(3, 'DUMMY', 3, '844423', 3, NULL, 237.0000, 237.0000, 47.6800, 350.0000, 350.0000, '2026-10-30 12:28:39', '2026-10-30 13:35:35', NULL, '[]'),
(4, 'DUMMY', 4, '844001', 4, NULL, 3835.0000, 3835.0000, 19.9500, 4600.0000, 4600.0000, '2026-10-30 13:18:49', '2026-10-30 13:36:11', NULL, '[]'),
(5, 'DUMMY', 5, '844002', 5, NULL, 878.0000, 878.0000, 25.2800, 1100.0000, 1100.0000, '2026-10-30 13:38:39', '2026-10-30 13:39:40', NULL, '[]'),
(6, 'DUMMY', 6, '803893', 6, NULL, 237.0000, 237.0000, 47.6800, 350.0000, 350.0000, '2026-10-30 13:42:30', '2026-10-30 13:42:30', NULL, '[]'),
(7, 'DUMMY', 7, '844431', 7, NULL, 1788.0000, 1788.0000, 28.6400, 2300.0000, 2300.0000, '2026-10-30 13:45:21', '2026-10-30 13:50:20', NULL, '[]'),
(8, 'DUMMY', 8, '844432', 8, NULL, 416.0000, 416.0000, 32.2100, 550.0000, 550.0000, '2026-10-30 13:48:46', '2026-10-30 13:50:43', NULL, '[]'),
(9, 'DUMMY', 9, '846361', 9, NULL, 1557.0000, 1557.0000, 63.7800, 2550.0000, 2550.0000, '2026-10-31 03:09:54', '2026-10-31 03:09:54', NULL, '[]'),
(10, 'DUMMY', 10, '846362', 10, NULL, 360.0000, 360.0000, 52.7800, 550.0000, 550.0000, '2026-10-31 03:13:28', '2026-10-31 03:13:28', NULL, '[]'),
(11, 'DUMMY', 11, '846936', 11, NULL, 1557.0000, 1557.0000, 63.7800, 2550.0000, 2550.0000, '2026-10-31 03:17:09', '2026-10-31 03:17:09', NULL, '[]'),
(12, 'DUMMY', 12, '846935', 12, NULL, 360.0000, 360.0000, 66.6700, 600.0000, 600.0000, '2026-10-31 03:19:45', '2026-10-31 03:19:45', NULL, '[]'),
(13, 'DUMMY', 13, '845751', 13, NULL, 1969.0000, 1969.0000, 39.6600, 2750.0000, 2750.0000, '2026-10-31 03:23:03', '2026-10-31 03:23:03', NULL, '[]'),
(14, 'DUMMY', 14, '845752', 14, NULL, 435.0000, 435.0000, 60.9200, 700.0000, 700.0000, '2026-10-31 03:24:47', '2026-10-31 03:24:47', NULL, '[]'),
(15, 'DUMMY', 15, '845753', 15, NULL, 124.0000, 124.0000, 29.0300, 160.0000, 160.0000, '2026-10-31 03:27:44', '2026-10-31 03:27:44', NULL, '[]'),
(16, 'DUMMY', 16, '844671', 16, NULL, 3123.0000, 3123.0000, 12.0700, 3500.0000, 3500.0000, '2026-10-31 03:31:59', '2026-10-31 03:31:59', NULL, '[]'),
(17, 'DUMMY', 17, '844672', 17, NULL, 1680.0000, 1680.0000, 27.9800, 2150.0000, 2150.0000, '2026-10-31 03:42:29', '2026-10-31 03:42:29', NULL, '[]'),
(18, 'DUMMY', 18, '844673', 18, NULL, 475.0000, 475.0000, 36.8400, 650.0000, 650.0000, '2026-10-31 03:44:57', '2026-10-31 03:44:57', NULL, '[]'),
(19, 'DUMMY', 19, '845193', 19, NULL, 1570.0000, 1570.0000, 21.0200, 1900.0000, 1900.0000, '2026-10-31 03:50:06', '2026-10-31 03:50:06', NULL, '[]'),
(20, 'DUMMY', 20, '845192', 20, NULL, 438.0000, 438.0000, 32.4200, 580.0000, 580.0000, '2026-10-31 03:52:48', '2026-11-02 12:34:42', NULL, '[]'),
(21, 'DUMMY', 21, '846286', 21, NULL, 5200.0000, 5200.0000, 23.0800, 6400.0000, 6400.0000, '2026-10-31 03:57:42', '2026-10-31 03:57:42', NULL, '[]'),
(22, 'DUMMY', 22, '846287', 22, NULL, 1096.0000, 1096.0000, 23.1800, 1350.0000, 1350.0000, '2026-10-31 04:00:45', '2026-10-31 04:00:45', NULL, '[]'),
(23, 'DUMMY', 23, '846084', 23, NULL, 1349.0000, 1349.0000, 18.6100, 1600.0000, 1600.0000, '2026-10-31 04:04:27', '2026-10-31 04:06:31', NULL, '[]'),
(24, 'DUMMY', 24, '846083', 24, NULL, 390.0000, 390.0000, 23.0800, 480.0000, 480.0000, '2026-10-31 04:47:53', '2026-10-31 04:48:38', NULL, '[]'),
(25, 'DUMMY', 25, '846069', 25, NULL, 125.0000, 125.0000, 4.0000, 130.0000, 130.0000, '2026-10-31 04:53:58', '2026-10-31 04:53:58', NULL, '[]'),
(26, 'DUMMY', 26, '845744', 26, NULL, 125.0000, 125.0000, 4.0000, 130.0000, 130.0000, '2026-10-31 04:59:15', '2026-10-31 04:59:15', NULL, '[]'),
(27, 'DUMMY', 27, '846070', 27, NULL, 125.0000, 125.0000, 4.0000, 130.0000, 130.0000, '2026-10-31 05:00:27', '2026-10-31 05:00:27', NULL, '[]'),
(28, 'DUMMY', 28, '846293', 28, NULL, 125.0000, 125.0000, 4.0000, 130.0000, 130.0000, '2026-10-31 05:01:48', '2026-10-31 05:01:48', NULL, '[]'),
(29, 'DUMMY', 29, '845745', 29, NULL, 125.0000, 125.0000, 4.0000, 130.0000, 130.0000, '2026-10-31 05:03:03', '2026-10-31 05:03:03', NULL, '[]'),
(30, 'DUMMY', 30, '846067', 30, NULL, 125.0000, 125.0000, 4.0000, 130.0000, 130.0000, '2026-10-31 05:05:17', '2026-10-31 05:05:17', NULL, '[]'),
(31, 'DUMMY', 31, '845895', 31, NULL, 23.0000, 23.0000, 30.4300, 30.0000, 30.0000, '2026-10-31 05:12:29', '2026-10-31 05:12:29', NULL, '[]'),
(32, 'DUMMY', 32, '845909', 32, NULL, 23.0000, 23.0000, 30.4300, 30.0000, 30.0000, '2026-10-31 05:15:51', '2026-10-31 05:15:51', NULL, '[]'),
(33, 'DUMMY', 33, '845881', 33, NULL, 22.0000, 22.0000, 59.0900, 35.0000, 35.0000, '2026-10-31 05:27:57', '2026-11-02 12:28:39', NULL, '[]'),
(34, 'DUMMY', 34, '845882', 34, NULL, 30.0000, 30.0000, 66.6700, 50.0000, 50.0000, '2026-10-31 05:29:27', '2026-10-31 05:29:27', NULL, '[]'),
(35, 'DUMMY', 35, '845883', 35, NULL, 40.0000, 40.0000, 50.0000, 60.0000, 60.0000, '2026-10-31 05:32:41', '2026-11-02 12:29:25', NULL, '[]'),
(36, 'DUMMY', 36, '845884', 36, NULL, 0.0000, 0.0000, 25.0000, 0.0000, 0.0000, '2026-10-31 05:38:21', '2026-10-31 05:38:21', NULL, '[]'),
(37, 'DUMMY', 37, '845885', 37, NULL, 62.0000, 62.0000, 61.2900, 100.0000, 100.0000, '2026-10-31 05:41:39', '2026-11-02 12:30:12', NULL, '[]'),
(38, 'DUMMY', 38, '845886', 38, NULL, 95.0000, 95.0000, 57.8900, 150.0000, 150.0000, '2026-10-31 05:42:59', '2026-11-02 12:32:45', NULL, '[]'),
(39, 'DUMMY', 39, '845887', 39, NULL, 146.0000, 146.0000, 23.2900, 180.0000, 180.0000, '2026-10-31 05:46:27', '2026-11-02 12:33:20', NULL, '[]'),
(40, 'DUMMY', 40, '845440', 40, NULL, 28.0000, 28.0000, 78.5700, 50.0000, 50.0000, '2026-10-31 05:49:47', '2026-10-31 05:49:47', NULL, '[]'),
(41, 'DUMMY', 41, '845565', 41, NULL, 47.0000, 47.0000, 48.9400, 70.0000, 70.0000, '2026-10-31 05:52:40', '2026-10-31 05:52:40', NULL, '[]'),
(42, 'DUMMY', 42, '845723', 42, NULL, 285.0000, 285.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:00:12', '2026-10-31 11:00:12', NULL, '[]'),
(43, 'DUMMY', 43, '845721', 43, NULL, 4928.0000, 4928.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:03:11', '2026-11-01 10:48:46', NULL, '[]'),
(44, 'DUMMY', 44, '845722', 44, NULL, 1047.0000, 1047.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:04:10', '2026-11-01 10:51:12', NULL, '[]'),
(45, 'DUMMY', 45, '845726', 45, NULL, 266.0000, 266.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:07:06', '2026-10-31 11:07:06', NULL, '[]'),
(46, 'DUMMY', 46, '845724', 46, NULL, 4843.0000, 4843.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:08:36', '2026-11-01 10:49:38', NULL, '[]'),
(47, 'DUMMY', 47, '845725', 47, NULL, 1006.0000, 1006.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:11:00', '2026-11-01 10:54:10', NULL, '[]'),
(48, 'DUMMY', 48, '845729', 48, NULL, 252.0000, 252.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:17:54', '2026-10-31 11:17:54', NULL, '[]'),
(49, 'DUMMY', 49, '845727', 49, NULL, 4551.0000, 4551.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:19:02', '2026-11-01 10:50:09', NULL, '[]'),
(50, 'DUMMY', 50, '845728', 50, NULL, 955.0000, 955.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:20:07', '2026-11-01 10:52:47', NULL, '[]'),
(51, 'DUMMY', 51, '845732', 51, NULL, 226.0000, 226.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:21:12', '2026-10-31 11:21:12', NULL, '[]'),
(52, 'DUMMY', 52, '845730', 52, NULL, 4052.0000, 4052.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:22:22', '2026-11-01 10:50:40', NULL, '[]'),
(53, 'DUMMY', 53, '845731', 53, NULL, 829.0000, 829.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:23:24', '2026-11-01 10:53:30', NULL, '[]'),
(54, 'DUMMY', 54, '845812', 54, NULL, 501.0000, 501.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:32:08', '2026-10-31 11:32:08', NULL, '[]'),
(55, 'DUMMY', 55, '845835', 55, NULL, 9600.0000, 9600.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:34:35', '2026-10-31 11:34:35', NULL, '[]'),
(56, 'DUMMY', 56, '845811', 56, NULL, 1953.0000, 1953.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:37:02', '2026-10-31 11:37:02', NULL, '[]'),
(57, 'DUMMY', 57, '845814', 57, NULL, 474.0000, 474.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:38:36', '2026-10-31 11:38:36', NULL, '[]'),
(58, 'DUMMY', 58, '845836', 58, NULL, 9138.0000, 9138.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:40:37', '2026-10-31 11:40:37', NULL, '[]'),
(59, 'DUMMY', 59, '845813', 59, NULL, 1869.0000, 1869.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:42:36', '2026-10-31 11:42:36', NULL, '[]'),
(60, 'DUMMY', 60, '845816', 60, NULL, 441.0000, 441.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:44:07', '2026-10-31 11:44:07', NULL, '[]'),
(61, 'DUMMY', 61, '845837', 61, NULL, 8487.0000, 8487.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:45:10', '2026-10-31 11:45:10', NULL, '[]'),
(62, 'DUMMY', 62, '845815', 62, NULL, 1698.0000, 1698.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:46:24', '2026-10-31 11:46:24', NULL, '[]'),
(63, 'DUMMY', 63, '845818', 63, NULL, 393.0000, 393.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:49:36', '2026-10-31 11:49:36', NULL, '[]'),
(64, 'DUMMY', 64, '845838', 64, NULL, 7632.0000, 7632.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:52:25', '2026-10-31 11:52:25', NULL, '[]'),
(65, 'DUMMY', 65, '845817', 65, NULL, 1539.0000, 1539.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:54:58', '2026-10-31 11:54:58', NULL, '[]'),
(66, 'DUMMY', 66, '845783', 66, NULL, 372.0000, 372.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 11:57:59', '2026-11-01 04:32:21', NULL, '[]'),
(67, 'DUMMY', 67, '845781', 67, NULL, 6437.0000, 6437.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:00:10', '2026-10-31 12:00:10', NULL, '[]'),
(68, 'DUMMY', 68, '845782', 68, NULL, 1402.0000, 1402.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:04:14', '2026-10-31 12:04:14', NULL, '[]'),
(69, 'DUMMY', 69, '845786', 69, NULL, 334.0000, 334.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:06:18', '2026-11-01 04:33:07', NULL, '[]'),
(70, 'DUMMY', 70, '845784', 70, NULL, 6050.0000, 6050.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:08:00', '2026-10-31 12:08:00', NULL, '[]'),
(71, 'DUMMY', 71, '845785', 71, NULL, 1284.0000, 1284.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:11:25', '2026-10-31 12:11:25', NULL, '[]'),
(72, 'DUMMY', 72, '845789', 72, NULL, 315.0000, 315.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:13:55', '2026-11-01 04:34:01', NULL, '[]'),
(73, 'DUMMY', 73, '845787', 73, NULL, 5787.0000, 5787.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:16:43', '2026-10-31 12:16:43', NULL, '[]'),
(74, 'DUMMY', 74, '845788', 74, NULL, 1227.0000, 1227.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:19:15', '2026-10-31 12:19:15', NULL, '[]'),
(75, 'DUMMY', 75, '845792', 75, NULL, 281.0000, 281.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:21:14', '2026-11-01 04:34:42', NULL, '[]'),
(76, 'DUMMY', 76, '845790', 76, NULL, 5377.0000, 5377.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:23:23', '2026-10-31 12:23:23', NULL, '[]'),
(77, 'DUMMY', 77, '845791', 77, NULL, 1091.0000, 1091.0000, -100.0000, 0.0000, 0.0000, '2026-10-31 12:25:51', '2026-10-31 12:25:51', NULL, '[]'),
(78, 'DUMMY', 78, '845846', 78, NULL, 404.0000, 404.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 02:38:50', '2026-11-01 02:38:50', NULL, '[]'),
(79, 'DUMMY', 79, '845845', 79, NULL, 1553.0000, 1553.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:05:40', '2026-11-01 03:05:40', NULL, '[]'),
(80, 'DUMMY', 80, '845848', 80, NULL, 369.0000, 369.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:08:02', '2026-11-01 03:08:02', NULL, '[]'),
(81, 'DUMMY', 81, '845847', 81, NULL, 1456.0000, 1456.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:09:28', '2026-11-01 03:09:28', NULL, '[]'),
(82, 'DUMMY', 82, '845850', 82, NULL, 355.0000, 355.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:13:23', '2026-11-01 03:13:23', NULL, '[]'),
(83, 'DUMMY', 83, '845849', 83, NULL, 1325.0000, 1325.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:14:44', '2026-11-01 03:14:44', NULL, '[]'),
(84, 'DUMMY', 84, '845852', 84, NULL, 312.0000, 312.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:16:21', '2026-11-01 03:16:21', NULL, '[]'),
(85, 'DUMMY', 85, '845851', 85, NULL, 1194.0000, 1194.0000, -100.0000, 0.0000, 0.0000, '2026-11-01 03:17:39', '2026-11-01 03:17:39', NULL, '[]'),
(86, 'DUMMY', 86, '845637', 86, NULL, 80.0000, 80.0000, 50.0000, 120.0000, 120.0000, '2026-11-01 03:23:40', '2026-11-01 03:58:53', NULL, '[]'),
(87, 'DUMMY', 87, '845638', 87, NULL, 90.0000, 90.0000, 66.6700, 150.0000, 150.0000, '2026-11-01 03:24:50', '2026-11-01 03:59:16', NULL, '[]'),
(88, 'DUMMY', 88, '844014', 88, NULL, 133.0000, 133.0000, 20.3000, 160.0000, 160.0000, '2026-11-01 03:31:58', '2026-11-01 03:31:58', NULL, '[]'),
(89, 'DUMMY', 89, '803891', 89, NULL, 242.0000, 242.0000, 11.5700, 270.0000, 270.0000, '2026-11-01 03:33:34', '2026-11-01 03:33:34', NULL, '[]'),
(90, 'DUMMY', 90, '845896', 90, NULL, 21.0000, 21.0000, 42.8600, 30.0000, 30.0000, '2026-11-01 03:39:46', '2026-11-01 03:39:46', NULL, '[]'),
(91, 'DUMMY', 91, '845106', 91, NULL, 30.0000, 30.0000, 100.0000, 60.0000, 60.0000, '2026-11-01 03:42:05', '2026-11-01 03:42:05', NULL, '[]'),
(92, 'DUMMY', 92, '845938', 92, NULL, 13.0000, 13.0000, 15.3800, 15.0000, 15.0000, '2026-11-01 03:51:49', '2026-11-01 03:51:49', NULL, '[]'),
(93, 'DUMMY', 93, '845937', 93, NULL, 25.0000, 25.0000, 20.0000, 30.0000, 30.0000, '2026-11-01 03:57:55', '2026-11-01 03:57:55', NULL, '[]'),
(94, 'DUMMY', 94, '845561', 94, NULL, 91.0000, 91.0000, 20.8800, 110.0000, 110.0000, '2026-11-01 04:01:42', '2026-11-01 04:01:42', NULL, '[]'),
(95, 'DUMMY', 95, '845687', 95, NULL, 119.0000, 119.0000, 51.2600, 180.0000, 180.0000, '2026-11-01 04:03:54', '2026-11-01 04:03:54', NULL, '[]'),
(96, 'DUMMY', 96, '845226', 96, NULL, 228.0000, 228.0000, 22.8100, 280.0000, 280.0000, '2026-11-01 04:05:21', '2026-11-01 04:05:21', NULL, '[]'),
(97, 'DUMMY', 97, '844254', 97, NULL, 233.0000, 233.0000, 20.1700, 280.0000, 280.0000, '2026-11-01 05:41:06', '2026-11-01 05:41:06', NULL, '[]'),
(98, 'DUMMY', 98, '844252', 98, NULL, 1568.0000, 1568.0000, 24.3600, 1950.0000, 1950.0000, '2026-11-01 05:42:17', '2026-11-01 05:42:17', NULL, '[]'),
(99, 'DUMMY', 99, '844253', 99, NULL, 435.0000, 435.0000, 14.9400, 500.0000, 500.0000, '2026-11-01 05:43:51', '2026-11-01 05:43:51', NULL, '[]'),
(100, 'DUMMY', 100, '844224', 100, NULL, 233.0000, 233.0000, 20.1700, 280.0000, 280.0000, '2026-11-01 05:48:00', '2026-11-01 05:48:00', NULL, '[]');

-- --------------------------------------------------------

--
-- Table structure for table `variation_group_prices`
--

CREATE TABLE `variation_group_prices` (
  `id` int(10) UNSIGNED NOT NULL,
  `variation_id` int(10) UNSIGNED NOT NULL,
  `price_group_id` int(10) UNSIGNED NOT NULL,
  `price_inc_tax` decimal(22,4) NOT NULL,
  `price_type` varchar(191) NOT NULL DEFAULT 'fixed',
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `variation_location_details`
--

CREATE TABLE `variation_location_details` (
  `id` int(10) UNSIGNED NOT NULL,
  `product_id` int(10) UNSIGNED NOT NULL,
  `product_variation_id` int(10) UNSIGNED NOT NULL COMMENT 'id from product_variations table',
  `variation_id` int(10) UNSIGNED NOT NULL,
  `location_id` int(10) UNSIGNED NOT NULL,
  `qty_available` decimal(22,4) NOT NULL DEFAULT 0.0000,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `variation_location_details`
--

INSERT INTO `variation_location_details` (`id`, `product_id`, `product_variation_id`, `variation_id`, `location_id`, `qty_available`, `created_at`, `updated_at`) VALUES
(1, 1, 1, 1, 1, 3.0000, '2026-10-30 12:03:06', '2026-11-02 03:14:35'),
(2, 4, 4, 4, 1, 7.0000, '2026-10-30 13:19:58', '2026-11-02 03:14:35'),
(3, 2, 2, 2, 1, 10.0000, '2026-10-30 13:34:05', '2026-11-02 03:14:35'),
(4, 3, 3, 3, 1, 12.0000, '2026-10-30 13:34:29', '2026-10-30 13:34:29'),
(5, 5, 5, 5, 1, 8.0000, '2026-10-30 13:39:09', '2026-11-02 03:14:35'),
(6, 6, 6, 6, 1, 18.0000, '2026-10-30 13:43:03', '2026-10-30 13:43:03'),
(7, 7, 7, 7, 1, 5.0000, '2026-10-30 13:46:20', '2026-10-30 13:46:20'),
(8, 8, 8, 8, 1, 5.0000, '2026-10-30 13:48:59', '2026-10-30 13:48:59'),
(9, 9, 9, 9, 1, 12.0000, '2026-10-31 03:10:18', '2026-10-31 03:10:18'),
(10, 10, 10, 10, 1, 9.0000, '2026-10-31 03:14:56', '2026-10-31 03:14:56'),
(11, 11, 11, 11, 1, 1.0000, '2026-10-31 03:17:40', '2026-10-31 03:17:40'),
(12, 12, 12, 12, 1, 12.0000, '2026-10-31 03:20:04', '2026-10-31 03:20:04'),
(13, 13, 13, 13, 1, 3.0000, '2026-10-31 03:23:15', '2026-10-31 03:23:15'),
(14, 14, 14, 14, 1, 9.0000, '2026-10-31 03:25:02', '2026-10-31 03:25:02'),
(15, 15, 15, 15, 1, 21.0000, '2026-10-31 03:28:11', '2026-10-31 03:28:11'),
(16, 16, 16, 16, 1, 5.0000, '2026-10-31 03:32:12', '2026-10-31 03:32:12'),
(17, 17, 17, 17, 1, 4.0000, '2026-10-31 03:42:50', '2026-10-31 03:42:50'),
(18, 18, 18, 18, 1, 3.0000, '2026-10-31 03:45:50', '2026-10-31 03:45:50'),
(19, 19, 19, 19, 1, 6.0000, '2026-10-31 03:51:10', '2026-10-31 03:51:10'),
(20, 20, 20, 20, 1, 12.0000, '2026-10-31 03:52:59', '2026-11-02 12:35:02'),
(21, 21, 21, 21, 1, 2.0000, '2026-10-31 03:58:53', '2026-10-31 03:58:53'),
(22, 22, 22, 22, 1, 4.0000, '2026-10-31 04:00:57', '2026-10-31 04:00:57'),
(23, 23, 23, 23, 1, 0.0000, '2026-10-31 04:05:05', '2026-12-15 15:15:35'),
(24, 24, 24, 24, 1, 2.0000, '2026-10-31 04:48:16', '2026-10-31 04:48:16'),
(25, 25, 25, 25, 1, 4.0000, '2026-10-31 04:54:21', '2026-10-31 04:54:21'),
(26, 26, 26, 26, 1, 12.0000, '2026-10-31 04:59:23', '2026-10-31 04:59:23'),
(27, 27, 27, 27, 1, 29.0000, '2026-10-31 05:00:47', '2026-10-31 05:00:47'),
(28, 28, 28, 28, 1, 24.0000, '2026-10-31 05:01:59', '2026-10-31 05:01:59'),
(29, 29, 29, 29, 1, 38.0000, '2026-10-31 05:03:39', '2026-10-31 05:03:39'),
(30, 30, 30, 30, 1, 4.0000, '2026-10-31 05:05:26', '2026-10-31 05:05:26'),
(31, 31, 31, 31, 1, 27.0000, '2026-10-31 05:14:19', '2026-10-31 05:14:19'),
(32, 32, 32, 32, 1, 395.0000, '2026-10-31 05:20:30', '2026-10-31 05:20:30'),
(33, 33, 33, 33, 1, 75.0000, '2026-10-31 05:28:09', '2026-11-02 12:28:54'),
(34, 34, 34, 34, 1, 38.0000, '2026-10-31 05:31:23', '2026-10-31 05:31:23'),
(35, 38, 38, 38, 1, 28.0000, '2026-10-31 05:43:08', '2026-11-02 12:32:55'),
(36, 40, 40, 40, 1, 7.0000, '2026-10-31 05:50:40', '2026-10-31 05:50:40'),
(37, 41, 41, 41, 1, 32.0000, '2026-10-31 05:52:56', '2026-10-31 05:52:56'),
(38, 55, 55, 55, 1, 6.0000, '2026-10-31 11:34:45', '2026-10-31 11:34:47'),
(39, 56, 56, 56, 1, 12.0000, '2026-10-31 11:37:12', '2026-10-31 11:37:12'),
(40, 58, 58, 58, 1, 3.0000, '2026-10-31 11:40:47', '2026-10-31 11:40:47'),
(41, 59, 59, 59, 1, 8.0000, '2026-10-31 11:42:45', '2026-10-31 11:42:45'),
(42, 61, 61, 61, 1, 4.0000, '2026-10-31 11:45:19', '2026-10-31 11:45:19'),
(43, 62, 62, 62, 1, 7.0000, '2026-10-31 11:46:44', '2026-10-31 11:46:44'),
(44, 64, 64, 64, 1, 4.0000, '2026-10-31 11:53:12', '2026-10-31 11:53:12'),
(45, 65, 65, 65, 1, 6.0000, '2026-10-31 11:55:06', '2026-10-31 11:55:06'),
(46, 67, 67, 67, 1, 7.0000, '2026-10-31 12:01:25', '2026-10-31 12:01:25'),
(47, 68, 68, 68, 1, 5.0000, '2026-10-31 12:04:25', '2026-10-31 12:04:25'),
(48, 70, 70, 70, 1, 7.0000, '2026-10-31 12:09:08', '2026-10-31 12:09:08'),
(49, 71, 71, 71, 1, 3.0000, '2026-10-31 12:12:11', '2026-10-31 12:12:11'),
(50, 73, 73, 73, 1, 3.0000, '2026-10-31 12:17:00', '2026-10-31 12:17:00'),
(51, 74, 74, 74, 1, 3.0000, '2026-10-31 12:19:25', '2026-10-31 12:19:25'),
(52, 76, 76, 76, 1, 5.0000, '2026-10-31 12:23:35', '2026-10-31 12:23:35'),
(53, 77, 77, 77, 1, 2.0000, '2026-10-31 12:26:14', '2026-10-31 12:26:14'),
(54, 78, 78, 78, 1, 10.0000, '2026-11-01 02:39:11', '2026-11-01 02:39:11'),
(55, 79, 79, 79, 1, 2.0000, '2026-11-01 03:06:24', '2026-11-01 03:06:24'),
(56, 80, 80, 80, 1, 12.0000, '2026-11-01 03:08:16', '2026-11-01 03:08:16'),
(57, 81, 81, 81, 1, 2.0000, '2026-11-01 03:09:45', '2026-11-01 03:09:45'),
(58, 82, 82, 82, 1, 8.0000, '2026-11-01 03:13:39', '2026-11-01 03:13:39'),
(59, 83, 83, 83, 1, 3.0000, '2026-11-01 03:14:56', '2026-11-01 03:14:56'),
(60, 84, 84, 84, 1, 14.0000, '2026-11-01 03:16:31', '2026-11-01 03:16:31'),
(61, 88, 88, 88, 1, 6.0000, '2026-11-01 03:32:14', '2026-11-01 03:32:14'),
(62, 89, 89, 89, 1, 6.0000, '2026-11-01 03:33:44', '2026-11-01 03:33:44'),
(63, 90, 90, 90, 1, 50.0000, '2026-11-01 03:40:14', '2026-11-01 03:40:14'),
(64, 91, 91, 91, 1, 50.0000, '2026-11-01 03:42:19', '2026-11-01 03:42:19'),
(65, 92, 92, 92, 1, 44.0000, '2026-11-01 03:55:59', '2026-11-01 03:55:59'),
(66, 93, 93, 93, 1, 29.0000, '2026-11-01 03:58:12', '2026-11-01 03:58:12'),
(67, 86, 86, 86, 1, 1.0000, '2026-11-01 03:59:02', '2026-11-01 03:59:02'),
(68, 87, 87, 87, 1, 1.0000, '2026-11-01 03:59:23', '2026-11-01 03:59:23'),
(69, 94, 94, 94, 1, 15.0000, '2026-11-01 04:02:01', '2026-11-01 04:02:01'),
(70, 96, 96, 96, 1, 30.0000, '2026-11-01 04:05:37', '2026-11-01 04:05:37'),
(71, 66, 66, 66, 1, 10.0000, '2026-11-01 04:32:32', '2026-11-01 04:32:32'),
(72, 69, 69, 69, 1, 10.0000, '2026-11-01 04:33:17', '2026-11-01 04:33:17'),
(73, 72, 72, 72, 1, 9.0000, '2026-11-01 04:34:13', '2026-11-01 04:34:13'),
(74, 75, 75, 75, 1, 13.0000, '2026-11-01 04:34:53', '2026-11-01 04:34:53'),
(75, 37, 37, 37, 1, 22.0000, '2026-11-01 06:37:39', '2026-11-02 12:32:18'),
(76, 43, 43, 43, 1, 4.0000, '2026-11-01 10:49:02', '2026-11-01 10:49:02'),
(77, 46, 46, 46, 1, 6.0000, '2026-11-01 10:49:46', '2026-11-01 10:49:46'),
(78, 49, 49, 49, 1, 3.0000, '2026-11-01 10:50:19', '2026-11-01 10:50:19'),
(79, 52, 52, 52, 1, 5.0000, '2026-11-01 10:50:48', '2026-11-01 10:50:48'),
(80, 47, 47, 47, 1, 5.0000, '2026-11-01 10:52:30', '2026-11-01 10:54:18'),
(81, 50, 50, 50, 1, 7.0000, '2026-11-01 10:52:57', '2026-11-01 10:52:57'),
(82, 53, 53, 53, 1, 5.0000, '2026-11-01 10:53:47', '2026-11-01 10:53:47'),
(83, 35, 35, 35, 1, 24.0000, '2026-11-02 12:29:40', '2026-11-02 12:29:40'),
(84, 39, 39, 39, 1, 34.0000, '2026-11-02 12:33:41', '2026-11-02 12:33:41'),
(85, 42, 42, 42, 1, -10.0000, '2026-12-15 15:15:35', '2026-12-15 15:15:35');

-- --------------------------------------------------------

--
-- Table structure for table `variation_templates`
--

CREATE TABLE `variation_templates` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `business_id` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `variation_value_templates`
--

CREATE TABLE `variation_value_templates` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `variation_template_id` int(10) UNSIGNED NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Table structure for table `warranties`
--

CREATE TABLE `warranties` (
  `id` int(10) UNSIGNED NOT NULL,
  `name` varchar(191) NOT NULL,
  `business_id` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `duration` int(11) NOT NULL,
  `duration_type` enum('days','months','years') NOT NULL,
  `created_at` timestamp NULL DEFAULT NULL,
  `updated_at` timestamp NULL DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `accounts`
--
ALTER TABLE `accounts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `accounts_business_id_index` (`business_id`),
  ADD KEY `accounts_account_type_id_index` (`account_type_id`),
  ADD KEY `accounts_created_by_index` (`created_by`);

--
-- Indexes for table `account_transactions`
--
ALTER TABLE `account_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `account_transactions_account_id_index` (`account_id`),
  ADD KEY `account_transactions_transaction_id_index` (`transaction_id`),
  ADD KEY `account_transactions_transaction_payment_id_index` (`transaction_payment_id`),
  ADD KEY `account_transactions_transfer_transaction_id_index` (`transfer_transaction_id`),
  ADD KEY `account_transactions_created_by_index` (`created_by`),
  ADD KEY `account_transactions_type_index` (`type`),
  ADD KEY `account_transactions_sub_type_index` (`sub_type`),
  ADD KEY `account_transactions_operation_date_index` (`operation_date`);

--
-- Indexes for table `account_types`
--
ALTER TABLE `account_types`
  ADD PRIMARY KEY (`id`),
  ADD KEY `account_types_parent_account_type_id_index` (`parent_account_type_id`),
  ADD KEY `account_types_business_id_index` (`business_id`);

--
-- Indexes for table `activity_log`
--
ALTER TABLE `activity_log`
  ADD PRIMARY KEY (`id`),
  ADD KEY `activity_log_log_name_index` (`log_name`);

--
-- Indexes for table `barcodes`
--
ALTER TABLE `barcodes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `barcodes_business_id_foreign` (`business_id`);

--
-- Indexes for table `bookings`
--
ALTER TABLE `bookings`
  ADD PRIMARY KEY (`id`),
  ADD KEY `bookings_contact_id_foreign` (`contact_id`),
  ADD KEY `bookings_business_id_foreign` (`business_id`),
  ADD KEY `bookings_created_by_foreign` (`created_by`),
  ADD KEY `bookings_table_id_index` (`table_id`),
  ADD KEY `bookings_waiter_id_index` (`waiter_id`),
  ADD KEY `bookings_location_id_index` (`location_id`),
  ADD KEY `bookings_booking_status_index` (`booking_status`),
  ADD KEY `bookings_correspondent_id_index` (`correspondent_id`);

--
-- Indexes for table `brands`
--
ALTER TABLE `brands`
  ADD PRIMARY KEY (`id`),
  ADD KEY `brands_business_id_foreign` (`business_id`),
  ADD KEY `brands_created_by_foreign` (`created_by`);

--
-- Indexes for table `business`
--
ALTER TABLE `business`
  ADD PRIMARY KEY (`id`),
  ADD KEY `business_owner_id_foreign` (`owner_id`),
  ADD KEY `business_currency_id_foreign` (`currency_id`),
  ADD KEY `business_default_sales_tax_foreign` (`default_sales_tax`);

--
-- Indexes for table `business_locations`
--
ALTER TABLE `business_locations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `business_locations_business_id_index` (`business_id`),
  ADD KEY `business_locations_invoice_scheme_id_foreign` (`invoice_scheme_id`),
  ADD KEY `business_locations_invoice_layout_id_foreign` (`invoice_layout_id`),
  ADD KEY `business_locations_sale_invoice_layout_id_index` (`sale_invoice_layout_id`),
  ADD KEY `business_locations_selling_price_group_id_index` (`selling_price_group_id`),
  ADD KEY `business_locations_receipt_printer_type_index` (`receipt_printer_type`),
  ADD KEY `business_locations_printer_id_index` (`printer_id`);

--
-- Indexes for table `cash_denominations`
--
ALTER TABLE `cash_denominations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cash_denominations_model_type_model_id_index` (`model_type`,`model_id`);

--
-- Indexes for table `cash_registers`
--
ALTER TABLE `cash_registers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cash_registers_business_id_foreign` (`business_id`),
  ADD KEY `cash_registers_user_id_foreign` (`user_id`),
  ADD KEY `cash_registers_location_id_index` (`location_id`);

--
-- Indexes for table `cash_register_transactions`
--
ALTER TABLE `cash_register_transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `cash_register_transactions_cash_register_id_foreign` (`cash_register_id`),
  ADD KEY `cash_register_transactions_transaction_id_index` (`transaction_id`),
  ADD KEY `cash_register_transactions_type_index` (`type`),
  ADD KEY `cash_register_transactions_transaction_type_index` (`transaction_type`),
  ADD KEY `cash_register_transactions_transaction_payment_id_foreign` (`transaction_payment_id`);

--
-- Indexes for table `categories`
--
ALTER TABLE `categories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `categories_business_id_foreign` (`business_id`),
  ADD KEY `categories_created_by_foreign` (`created_by`),
  ADD KEY `categories_parent_id_index` (`parent_id`);

--
-- Indexes for table `categorizables`
--
ALTER TABLE `categorizables`
  ADD KEY `categorizables_categorizable_type_categorizable_id_index` (`categorizable_type`,`categorizable_id`);

--
-- Indexes for table `contacts`
--
ALTER TABLE `contacts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `contacts_business_id_foreign` (`business_id`),
  ADD KEY `contacts_created_by_foreign` (`created_by`),
  ADD KEY `contacts_type_index` (`type`),
  ADD KEY `contacts_contact_status_index` (`contact_status`);

--
-- Indexes for table `currencies`
--
ALTER TABLE `currencies`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `customer_groups`
--
ALTER TABLE `customer_groups`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_groups_business_id_foreign` (`business_id`),
  ADD KEY `customer_groups_created_by_index` (`created_by`),
  ADD KEY `customer_groups_price_calculation_type_index` (`price_calculation_type`),
  ADD KEY `customer_groups_selling_price_group_id_index` (`selling_price_group_id`);

--
-- Indexes for table `dashboard_configurations`
--
ALTER TABLE `dashboard_configurations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `dashboard_configurations_business_id_foreign` (`business_id`);

--
-- Indexes for table `discounts`
--
ALTER TABLE `discounts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `discounts_business_id_index` (`business_id`),
  ADD KEY `discounts_brand_id_index` (`brand_id`),
  ADD KEY `discounts_category_id_index` (`category_id`),
  ADD KEY `discounts_location_id_index` (`location_id`),
  ADD KEY `discounts_priority_index` (`priority`),
  ADD KEY `discounts_spg_index` (`spg`);

--
-- Indexes for table `discount_variations`
--
ALTER TABLE `discount_variations`
  ADD KEY `discount_variations_discount_id_index` (`discount_id`),
  ADD KEY `discount_variations_variation_id_index` (`variation_id`);

--
-- Indexes for table `document_and_notes`
--
ALTER TABLE `document_and_notes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `document_and_notes_business_id_index` (`business_id`),
  ADD KEY `document_and_notes_notable_id_index` (`notable_id`),
  ADD KEY `document_and_notes_created_by_index` (`created_by`);

--
-- Indexes for table `expense_categories`
--
ALTER TABLE `expense_categories`
  ADD PRIMARY KEY (`id`),
  ADD KEY `expense_categories_business_id_foreign` (`business_id`);

--
-- Indexes for table `group_sub_taxes`
--
ALTER TABLE `group_sub_taxes`
  ADD KEY `group_sub_taxes_group_tax_id_foreign` (`group_tax_id`),
  ADD KEY `group_sub_taxes_tax_id_foreign` (`tax_id`);

--
-- Indexes for table `invoice_layouts`
--
ALTER TABLE `invoice_layouts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `invoice_layouts_business_id_foreign` (`business_id`);

--
-- Indexes for table `invoice_schemes`
--
ALTER TABLE `invoice_schemes`
  ADD PRIMARY KEY (`id`),
  ADD KEY `invoice_schemes_business_id_foreign` (`business_id`),
  ADD KEY `invoice_schemes_scheme_type_index` (`scheme_type`),
  ADD KEY `invoice_schemes_number_type_index` (`number_type`);

--
-- Indexes for table `media`
--
ALTER TABLE `media`
  ADD PRIMARY KEY (`id`),
  ADD KEY `media_model_type_model_id_index` (`model_type`,`model_id`),
  ADD KEY `media_business_id_index` (`business_id`),
  ADD KEY `media_uploaded_by_index` (`uploaded_by`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`model_id`,`model_type`),
  ADD KEY `model_has_permissions_model_type_model_id_index` (`model_type`,`model_id`);

--
-- Indexes for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD PRIMARY KEY (`role_id`,`model_id`,`model_type`),
  ADD KEY `model_has_roles_model_type_model_id_index` (`model_type`,`model_id`);

--
-- Indexes for table `notifications`
--
ALTER TABLE `notifications`
  ADD PRIMARY KEY (`id`),
  ADD KEY `notifications_notifiable_type_notifiable_id_index` (`notifiable_type`,`notifiable_id`);

--
-- Indexes for table `notification_templates`
--
ALTER TABLE `notification_templates`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `oauth_access_tokens`
--
ALTER TABLE `oauth_access_tokens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `oauth_access_tokens_user_id_index` (`user_id`);

--
-- Indexes for table `oauth_auth_codes`
--
ALTER TABLE `oauth_auth_codes`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `oauth_clients`
--
ALTER TABLE `oauth_clients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `oauth_clients_user_id_index` (`user_id`);

--
-- Indexes for table `oauth_personal_access_clients`
--
ALTER TABLE `oauth_personal_access_clients`
  ADD PRIMARY KEY (`id`),
  ADD KEY `oauth_personal_access_clients_client_id_index` (`client_id`);

--
-- Indexes for table `oauth_refresh_tokens`
--
ALTER TABLE `oauth_refresh_tokens`
  ADD PRIMARY KEY (`id`),
  ADD KEY `oauth_refresh_tokens_access_token_id_index` (`access_token_id`);

--
-- Indexes for table `offline_sync_records`
--
ALTER TABLE `offline_sync_records`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `offline_sync_records_client_uuid_unique` (`client_uuid`),
  ADD KEY `offline_sync_records_business_id_status_index` (`business_id`,`status`);

--
-- Indexes for table `packages`
--
ALTER TABLE `packages`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `password_resets`
--
ALTER TABLE `password_resets`
  ADD KEY `password_resets_email_index` (`email`);

--
-- Indexes for table `permissions`
--
ALTER TABLE `permissions`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `printers`
--
ALTER TABLE `printers`
  ADD PRIMARY KEY (`id`),
  ADD KEY `printers_business_id_foreign` (`business_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`id`),
  ADD KEY `products_brand_id_foreign` (`brand_id`),
  ADD KEY `products_category_id_foreign` (`category_id`),
  ADD KEY `products_sub_category_id_foreign` (`sub_category_id`),
  ADD KEY `products_tax_foreign` (`tax`),
  ADD KEY `products_name_index` (`name`),
  ADD KEY `products_business_id_index` (`business_id`),
  ADD KEY `products_unit_id_index` (`unit_id`),
  ADD KEY `products_created_by_index` (`created_by`),
  ADD KEY `products_warranty_id_index` (`warranty_id`),
  ADD KEY `products_type_index` (`type`),
  ADD KEY `products_tax_type_index` (`tax_type`),
  ADD KEY `products_barcode_type_index` (`barcode_type`),
  ADD KEY `products_secondary_unit_id_index` (`secondary_unit_id`),
  ADD KEY `products_sku_index` (`sku`);

--
-- Indexes for table `product_locations`
--
ALTER TABLE `product_locations`
  ADD KEY `product_locations_product_id_index` (`product_id`),
  ADD KEY `product_locations_location_id_index` (`location_id`);

--
-- Indexes for table `product_racks`
--
ALTER TABLE `product_racks`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_racks_business_id_index` (`business_id`),
  ADD KEY `product_racks_location_id_index` (`location_id`),
  ADD KEY `product_racks_product_id_index` (`product_id`);

--
-- Indexes for table `product_variations`
--
ALTER TABLE `product_variations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `product_variations_name_index` (`name`),
  ADD KEY `product_variations_product_id_index` (`product_id`);

--
-- Indexes for table `purchase_lines`
--
ALTER TABLE `purchase_lines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `purchase_lines_transaction_id_foreign` (`transaction_id`),
  ADD KEY `purchase_lines_product_id_foreign` (`product_id`),
  ADD KEY `purchase_lines_variation_id_foreign` (`variation_id`),
  ADD KEY `purchase_lines_tax_id_foreign` (`tax_id`),
  ADD KEY `purchase_lines_sub_unit_id_index` (`sub_unit_id`),
  ADD KEY `purchase_lines_lot_number_index` (`lot_number`);

--
-- Indexes for table `reference_counts`
--
ALTER TABLE `reference_counts`
  ADD PRIMARY KEY (`id`),
  ADD KEY `reference_counts_business_id_index` (`business_id`);

--
-- Indexes for table `res_product_modifier_sets`
--
ALTER TABLE `res_product_modifier_sets`
  ADD KEY `res_product_modifier_sets_modifier_set_id_foreign` (`modifier_set_id`);

--
-- Indexes for table `res_tables`
--
ALTER TABLE `res_tables`
  ADD PRIMARY KEY (`id`),
  ADD KEY `res_tables_business_id_foreign` (`business_id`);

--
-- Indexes for table `roles`
--
ALTER TABLE `roles`
  ADD PRIMARY KEY (`id`),
  ADD KEY `roles_business_id_foreign` (`business_id`);

--
-- Indexes for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD PRIMARY KEY (`permission_id`,`role_id`),
  ADD KEY `role_has_permissions_role_id_foreign` (`role_id`);

--
-- Indexes for table `selling_price_groups`
--
ALTER TABLE `selling_price_groups`
  ADD PRIMARY KEY (`id`),
  ADD KEY `selling_price_groups_business_id_foreign` (`business_id`);

--
-- Indexes for table `sessions`
--
ALTER TABLE `sessions`
  ADD UNIQUE KEY `sessions_id_unique` (`id`);

--
-- Indexes for table `stock_adjustment_lines`
--
ALTER TABLE `stock_adjustment_lines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `stock_adjustment_lines_product_id_foreign` (`product_id`),
  ADD KEY `stock_adjustment_lines_variation_id_foreign` (`variation_id`),
  ADD KEY `stock_adjustment_lines_transaction_id_index` (`transaction_id`),
  ADD KEY `stock_adjustment_lines_lot_no_line_id_index` (`lot_no_line_id`);

--
-- Indexes for table `subscriptions`
--
ALTER TABLE `subscriptions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `subscriptions_business_id_foreign` (`business_id`),
  ADD KEY `subscriptions_package_id_index` (`package_id`),
  ADD KEY `subscriptions_created_id_index` (`created_id`);

--
-- Indexes for table `superadmin_communicator_logs`
--
ALTER TABLE `superadmin_communicator_logs`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `superadmin_coupons`
--
ALTER TABLE `superadmin_coupons`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `superadmin_frontend_pages`
--
ALTER TABLE `superadmin_frontend_pages`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `system`
--
ALTER TABLE `system`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `tax_rates`
--
ALTER TABLE `tax_rates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `tax_rates_business_id_foreign` (`business_id`),
  ADD KEY `tax_rates_created_by_foreign` (`created_by`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `transactions_tax_id_foreign` (`tax_id`),
  ADD KEY `transactions_business_id_index` (`business_id`),
  ADD KEY `transactions_type_index` (`type`),
  ADD KEY `transactions_contact_id_index` (`contact_id`),
  ADD KEY `transactions_transaction_date_index` (`transaction_date`),
  ADD KEY `transactions_created_by_index` (`created_by`),
  ADD KEY `transactions_location_id_index` (`location_id`),
  ADD KEY `transactions_expense_for_foreign` (`expense_for`),
  ADD KEY `transactions_expense_category_id_index` (`expense_category_id`),
  ADD KEY `transactions_sub_type_index` (`sub_type`),
  ADD KEY `transactions_return_parent_id_index` (`return_parent_id`),
  ADD KEY `type` (`type`),
  ADD KEY `transactions_status_index` (`status`),
  ADD KEY `transactions_sub_status_index` (`sub_status`),
  ADD KEY `transactions_res_table_id_index` (`res_table_id`),
  ADD KEY `transactions_res_waiter_id_index` (`res_waiter_id`),
  ADD KEY `transactions_res_order_status_index` (`res_order_status`),
  ADD KEY `transactions_payment_status_index` (`payment_status`),
  ADD KEY `transactions_discount_type_index` (`discount_type`),
  ADD KEY `transactions_commission_agent_index` (`commission_agent`),
  ADD KEY `transactions_transfer_parent_id_index` (`transfer_parent_id`),
  ADD KEY `transactions_types_of_service_id_index` (`types_of_service_id`),
  ADD KEY `transactions_packing_charge_type_index` (`packing_charge_type`),
  ADD KEY `transactions_recur_parent_id_index` (`recur_parent_id`),
  ADD KEY `transactions_selling_price_group_id_index` (`selling_price_group_id`),
  ADD KEY `transactions_delivery_date_index` (`delivery_date`),
  ADD KEY `transactions_delivery_person_index` (`delivery_person`);

--
-- Indexes for table `transaction_payments`
--
ALTER TABLE `transaction_payments`
  ADD PRIMARY KEY (`id`),
  ADD KEY `transaction_payments_transaction_id_foreign` (`transaction_id`),
  ADD KEY `transaction_payments_created_by_index` (`created_by`),
  ADD KEY `transaction_payments_parent_id_index` (`parent_id`),
  ADD KEY `transaction_payments_payment_type_index` (`payment_type`);

--
-- Indexes for table `transaction_sell_lines`
--
ALTER TABLE `transaction_sell_lines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `transaction_sell_lines_transaction_id_foreign` (`transaction_id`),
  ADD KEY `transaction_sell_lines_product_id_foreign` (`product_id`),
  ADD KEY `transaction_sell_lines_variation_id_foreign` (`variation_id`),
  ADD KEY `transaction_sell_lines_tax_id_foreign` (`tax_id`),
  ADD KEY `transaction_sell_lines_children_type_index` (`children_type`),
  ADD KEY `transaction_sell_lines_parent_sell_line_id_index` (`parent_sell_line_id`),
  ADD KEY `transaction_sell_lines_line_discount_type_index` (`line_discount_type`),
  ADD KEY `transaction_sell_lines_discount_id_index` (`discount_id`),
  ADD KEY `transaction_sell_lines_lot_no_line_id_index` (`lot_no_line_id`),
  ADD KEY `transaction_sell_lines_sub_unit_id_index` (`sub_unit_id`);

--
-- Indexes for table `transaction_sell_lines_purchase_lines`
--
ALTER TABLE `transaction_sell_lines_purchase_lines`
  ADD PRIMARY KEY (`id`),
  ADD KEY `sell_line_id` (`sell_line_id`),
  ADD KEY `stock_adjustment_line_id` (`stock_adjustment_line_id`),
  ADD KEY `purchase_line_id` (`purchase_line_id`);

--
-- Indexes for table `types_of_services`
--
ALTER TABLE `types_of_services`
  ADD PRIMARY KEY (`id`),
  ADD KEY `types_of_services_business_id_index` (`business_id`);

--
-- Indexes for table `units`
--
ALTER TABLE `units`
  ADD PRIMARY KEY (`id`),
  ADD KEY `units_business_id_foreign` (`business_id`),
  ADD KEY `units_created_by_foreign` (`created_by`),
  ADD KEY `units_base_unit_id_index` (`base_unit_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `users_username_unique` (`username`),
  ADD KEY `users_business_id_foreign` (`business_id`),
  ADD KEY `users_user_type_index` (`user_type`),
  ADD KEY `users_crm_contact_id_foreign` (`crm_contact_id`);

--
-- Indexes for table `user_contact_access`
--
ALTER TABLE `user_contact_access`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_contact_access_user_id_index` (`user_id`),
  ADD KEY `user_contact_access_contact_id_index` (`contact_id`);

--
-- Indexes for table `variations`
--
ALTER TABLE `variations`
  ADD PRIMARY KEY (`id`),
  ADD KEY `variations_product_id_foreign` (`product_id`),
  ADD KEY `variations_product_variation_id_foreign` (`product_variation_id`),
  ADD KEY `variations_name_index` (`name`),
  ADD KEY `variations_sub_sku_index` (`sub_sku`),
  ADD KEY `variations_variation_value_id_index` (`variation_value_id`);

--
-- Indexes for table `variation_group_prices`
--
ALTER TABLE `variation_group_prices`
  ADD PRIMARY KEY (`id`),
  ADD KEY `variation_group_prices_variation_id_foreign` (`variation_id`),
  ADD KEY `variation_group_prices_price_group_id_foreign` (`price_group_id`);

--
-- Indexes for table `variation_location_details`
--
ALTER TABLE `variation_location_details`
  ADD PRIMARY KEY (`id`),
  ADD KEY `variation_location_details_location_id_foreign` (`location_id`),
  ADD KEY `variation_location_details_product_id_index` (`product_id`),
  ADD KEY `variation_location_details_product_variation_id_index` (`product_variation_id`),
  ADD KEY `variation_location_details_variation_id_index` (`variation_id`);

--
-- Indexes for table `variation_templates`
--
ALTER TABLE `variation_templates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `variation_templates_business_id_foreign` (`business_id`);

--
-- Indexes for table `variation_value_templates`
--
ALTER TABLE `variation_value_templates`
  ADD PRIMARY KEY (`id`),
  ADD KEY `variation_value_templates_name_index` (`name`),
  ADD KEY `variation_value_templates_variation_template_id_index` (`variation_template_id`);

--
-- Indexes for table `warranties`
--
ALTER TABLE `warranties`
  ADD PRIMARY KEY (`id`),
  ADD KEY `warranties_business_id_index` (`business_id`),
  ADD KEY `warranties_duration_type_index` (`duration_type`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `accounts`
--
ALTER TABLE `accounts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `account_transactions`
--
ALTER TABLE `account_transactions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `account_types`
--
ALTER TABLE `account_types`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `activity_log`
--
ALTER TABLE `activity_log`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=50;

--
-- AUTO_INCREMENT for table `barcodes`
--
ALTER TABLE `barcodes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `bookings`
--
ALTER TABLE `bookings`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `brands`
--
ALTER TABLE `brands`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `business`
--
ALTER TABLE `business`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `business_locations`
--
ALTER TABLE `business_locations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `cash_denominations`
--
ALTER TABLE `cash_denominations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `cash_registers`
--
ALTER TABLE `cash_registers`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `cash_register_transactions`
--
ALTER TABLE `cash_register_transactions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `categories`
--
ALTER TABLE `categories`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `contacts`
--
ALTER TABLE `contacts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `currencies`
--
ALTER TABLE `currencies`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=143;

--
-- AUTO_INCREMENT for table `customer_groups`
--
ALTER TABLE `customer_groups`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `dashboard_configurations`
--
ALTER TABLE `dashboard_configurations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `discounts`
--
ALTER TABLE `discounts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `document_and_notes`
--
ALTER TABLE `document_and_notes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `expense_categories`
--
ALTER TABLE `expense_categories`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `invoice_layouts`
--
ALTER TABLE `invoice_layouts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `invoice_schemes`
--
ALTER TABLE `invoice_schemes`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `media`
--
ALTER TABLE `media`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=102;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=321;

--
-- AUTO_INCREMENT for table `notification_templates`
--
ALTER TABLE `notification_templates`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `oauth_clients`
--
ALTER TABLE `oauth_clients`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `oauth_personal_access_clients`
--
ALTER TABLE `oauth_personal_access_clients`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `offline_sync_records`
--
ALTER TABLE `offline_sync_records`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `packages`
--
ALTER TABLE `packages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `permissions`
--
ALTER TABLE `permissions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=84;

--
-- AUTO_INCREMENT for table `printers`
--
ALTER TABLE `printers`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `product_racks`
--
ALTER TABLE `product_racks`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `product_variations`
--
ALTER TABLE `product_variations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `purchase_lines`
--
ALTER TABLE `purchase_lines`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=86;

--
-- AUTO_INCREMENT for table `reference_counts`
--
ALTER TABLE `reference_counts`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `res_tables`
--
ALTER TABLE `res_tables`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `roles`
--
ALTER TABLE `roles`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `selling_price_groups`
--
ALTER TABLE `selling_price_groups`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `stock_adjustment_lines`
--
ALTER TABLE `stock_adjustment_lines`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `subscriptions`
--
ALTER TABLE `subscriptions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `superadmin_communicator_logs`
--
ALTER TABLE `superadmin_communicator_logs`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `superadmin_coupons`
--
ALTER TABLE `superadmin_coupons`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `superadmin_frontend_pages`
--
ALTER TABLE `superadmin_frontend_pages`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `system`
--
ALTER TABLE `system`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=26;

--
-- AUTO_INCREMENT for table `tax_rates`
--
ALTER TABLE `tax_rates`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=91;

--
-- AUTO_INCREMENT for table `transaction_payments`
--
ALTER TABLE `transaction_payments`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `transaction_sell_lines`
--
ALTER TABLE `transaction_sell_lines`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `transaction_sell_lines_purchase_lines`
--
ALTER TABLE `transaction_sell_lines_purchase_lines`
  MODIFY `id` bigint(20) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `types_of_services`
--
ALTER TABLE `types_of_services`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `units`
--
ALTER TABLE `units`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT for table `user_contact_access`
--
ALTER TABLE `user_contact_access`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `variations`
--
ALTER TABLE `variations`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=101;

--
-- AUTO_INCREMENT for table `variation_group_prices`
--
ALTER TABLE `variation_group_prices`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `variation_location_details`
--
ALTER TABLE `variation_location_details`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=86;

--
-- AUTO_INCREMENT for table `variation_templates`
--
ALTER TABLE `variation_templates`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `variation_value_templates`
--
ALTER TABLE `variation_value_templates`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `warranties`
--
ALTER TABLE `warranties`
  MODIFY `id` int(10) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `barcodes`
--
ALTER TABLE `barcodes`
  ADD CONSTRAINT `barcodes_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `bookings`
--
ALTER TABLE `bookings`
  ADD CONSTRAINT `bookings_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bookings_contact_id_foreign` FOREIGN KEY (`contact_id`) REFERENCES `contacts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `bookings_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `brands`
--
ALTER TABLE `brands`
  ADD CONSTRAINT `brands_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `brands_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `business`
--
ALTER TABLE `business`
  ADD CONSTRAINT `business_currency_id_foreign` FOREIGN KEY (`currency_id`) REFERENCES `currencies` (`id`),
  ADD CONSTRAINT `business_default_sales_tax_foreign` FOREIGN KEY (`default_sales_tax`) REFERENCES `tax_rates` (`id`),
  ADD CONSTRAINT `business_owner_id_foreign` FOREIGN KEY (`owner_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `business_locations`
--
ALTER TABLE `business_locations`
  ADD CONSTRAINT `business_locations_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `business_locations_invoice_layout_id_foreign` FOREIGN KEY (`invoice_layout_id`) REFERENCES `invoice_layouts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `business_locations_invoice_scheme_id_foreign` FOREIGN KEY (`invoice_scheme_id`) REFERENCES `invoice_schemes` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `cash_registers`
--
ALTER TABLE `cash_registers`
  ADD CONSTRAINT `cash_registers_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cash_registers_user_id_foreign` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `cash_register_transactions`
--
ALTER TABLE `cash_register_transactions`
  ADD CONSTRAINT `cash_register_transactions_cash_register_id_foreign` FOREIGN KEY (`cash_register_id`) REFERENCES `cash_registers` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cash_register_transactions_transaction_payment_id_foreign` FOREIGN KEY (`transaction_payment_id`) REFERENCES `transaction_payments` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `categories`
--
ALTER TABLE `categories`
  ADD CONSTRAINT `categories_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `categories_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `contacts`
--
ALTER TABLE `contacts`
  ADD CONSTRAINT `contacts_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `contacts_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `customer_groups`
--
ALTER TABLE `customer_groups`
  ADD CONSTRAINT `customer_groups_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `dashboard_configurations`
--
ALTER TABLE `dashboard_configurations`
  ADD CONSTRAINT `dashboard_configurations_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `expense_categories`
--
ALTER TABLE `expense_categories`
  ADD CONSTRAINT `expense_categories_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `group_sub_taxes`
--
ALTER TABLE `group_sub_taxes`
  ADD CONSTRAINT `group_sub_taxes_group_tax_id_foreign` FOREIGN KEY (`group_tax_id`) REFERENCES `tax_rates` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `group_sub_taxes_tax_id_foreign` FOREIGN KEY (`tax_id`) REFERENCES `tax_rates` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `invoice_layouts`
--
ALTER TABLE `invoice_layouts`
  ADD CONSTRAINT `invoice_layouts_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `invoice_schemes`
--
ALTER TABLE `invoice_schemes`
  ADD CONSTRAINT `invoice_schemes_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_permissions`
--
ALTER TABLE `model_has_permissions`
  ADD CONSTRAINT `model_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `model_has_roles`
--
ALTER TABLE `model_has_roles`
  ADD CONSTRAINT `model_has_roles_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `printers`
--
ALTER TABLE `printers`
  ADD CONSTRAINT `printers_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_brand_id_foreign` FOREIGN KEY (`brand_id`) REFERENCES `brands` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `products_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `products_category_id_foreign` FOREIGN KEY (`category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `products_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `products_sub_category_id_foreign` FOREIGN KEY (`sub_category_id`) REFERENCES `categories` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `products_tax_foreign` FOREIGN KEY (`tax`) REFERENCES `tax_rates` (`id`),
  ADD CONSTRAINT `products_unit_id_foreign` FOREIGN KEY (`unit_id`) REFERENCES `units` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `product_variations`
--
ALTER TABLE `product_variations`
  ADD CONSTRAINT `product_variations_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `purchase_lines`
--
ALTER TABLE `purchase_lines`
  ADD CONSTRAINT `purchase_lines_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchase_lines_tax_id_foreign` FOREIGN KEY (`tax_id`) REFERENCES `tax_rates` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchase_lines_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `purchase_lines_variation_id_foreign` FOREIGN KEY (`variation_id`) REFERENCES `variations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `res_product_modifier_sets`
--
ALTER TABLE `res_product_modifier_sets`
  ADD CONSTRAINT `res_product_modifier_sets_modifier_set_id_foreign` FOREIGN KEY (`modifier_set_id`) REFERENCES `products` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `res_tables`
--
ALTER TABLE `res_tables`
  ADD CONSTRAINT `res_tables_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `roles`
--
ALTER TABLE `roles`
  ADD CONSTRAINT `roles_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `role_has_permissions`
--
ALTER TABLE `role_has_permissions`
  ADD CONSTRAINT `role_has_permissions_permission_id_foreign` FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `role_has_permissions_role_id_foreign` FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `selling_price_groups`
--
ALTER TABLE `selling_price_groups`
  ADD CONSTRAINT `selling_price_groups_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `stock_adjustment_lines`
--
ALTER TABLE `stock_adjustment_lines`
  ADD CONSTRAINT `stock_adjustment_lines_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_adjustment_lines_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `stock_adjustment_lines_variation_id_foreign` FOREIGN KEY (`variation_id`) REFERENCES `variations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `subscriptions`
--
ALTER TABLE `subscriptions`
  ADD CONSTRAINT `subscriptions_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `tax_rates`
--
ALTER TABLE `tax_rates`
  ADD CONSTRAINT `tax_rates_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `tax_rates_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `transactions_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_contact_id_foreign` FOREIGN KEY (`contact_id`) REFERENCES `contacts` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_expense_category_id_foreign` FOREIGN KEY (`expense_category_id`) REFERENCES `expense_categories` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_expense_for_foreign` FOREIGN KEY (`expense_for`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_location_id_foreign` FOREIGN KEY (`location_id`) REFERENCES `business_locations` (`id`),
  ADD CONSTRAINT `transactions_tax_id_foreign` FOREIGN KEY (`tax_id`) REFERENCES `tax_rates` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `transaction_payments`
--
ALTER TABLE `transaction_payments`
  ADD CONSTRAINT `transaction_payments_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `transaction_sell_lines`
--
ALTER TABLE `transaction_sell_lines`
  ADD CONSTRAINT `transaction_sell_lines_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transaction_sell_lines_tax_id_foreign` FOREIGN KEY (`tax_id`) REFERENCES `tax_rates` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transaction_sell_lines_transaction_id_foreign` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transaction_sell_lines_variation_id_foreign` FOREIGN KEY (`variation_id`) REFERENCES `variations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `units`
--
ALTER TABLE `units`
  ADD CONSTRAINT `units_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `units_created_by_foreign` FOREIGN KEY (`created_by`) REFERENCES `users` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `users`
--
ALTER TABLE `users`
  ADD CONSTRAINT `users_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `users_crm_contact_id_foreign` FOREIGN KEY (`crm_contact_id`) REFERENCES `contacts` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `variations`
--
ALTER TABLE `variations`
  ADD CONSTRAINT `variations_product_id_foreign` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `variations_product_variation_id_foreign` FOREIGN KEY (`product_variation_id`) REFERENCES `product_variations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `variation_group_prices`
--
ALTER TABLE `variation_group_prices`
  ADD CONSTRAINT `variation_group_prices_price_group_id_foreign` FOREIGN KEY (`price_group_id`) REFERENCES `selling_price_groups` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `variation_group_prices_variation_id_foreign` FOREIGN KEY (`variation_id`) REFERENCES `variations` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `variation_location_details`
--
ALTER TABLE `variation_location_details`
  ADD CONSTRAINT `variation_location_details_location_id_foreign` FOREIGN KEY (`location_id`) REFERENCES `business_locations` (`id`),
  ADD CONSTRAINT `variation_location_details_variation_id_foreign` FOREIGN KEY (`variation_id`) REFERENCES `variations` (`id`);

--
-- Constraints for table `variation_templates`
--
ALTER TABLE `variation_templates`
  ADD CONSTRAINT `variation_templates_business_id_foreign` FOREIGN KEY (`business_id`) REFERENCES `business` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `variation_value_templates`
--
ALTER TABLE `variation_value_templates`
  ADD CONSTRAINT `variation_value_templates_variation_template_id_foreign` FOREIGN KEY (`variation_template_id`) REFERENCES `variation_templates` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
