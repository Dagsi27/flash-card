<?php

declare(strict_types=1);

namespace App\Http\Request\Settings;

use Symfony\Component\Validator\Constraints as Assert;

readonly class UpdateSettingsRequest
{
    public function __construct(
        #[Assert\Positive]
        #[Assert\LessThanOrEqual(500)]
        public int $dailyGoal,
        public bool $reminderEnabled,
        #[Assert\Regex(pattern: '/^([01]\d|2[0-3]):[0-5]\d$/')]
        public string $reminderTime,
    ) {
    }
}
