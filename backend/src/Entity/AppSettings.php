<?php

declare(strict_types=1);

namespace App\Entity;

use App\Repository\AppSettingsRepository;
use Doctrine\DBAL\Types\Types;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: AppSettingsRepository::class)]
#[ORM\Table(name: 'app_settings')]
class AppSettings
{
    public const int DEFAULT_DAILY_GOAL = 10;
    public const string DEFAULT_REMINDER_TIME = '08:00';

    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(type: Types::INTEGER)]
    private ?int $id = null;

    public function __construct(
        #[ORM\Column(type: Types::INTEGER)]
        private int $dailyGoal,
        #[ORM\Column(type: Types::BOOLEAN)]
        private bool $reminderEnabled,
        #[ORM\Column(type: Types::TIME_IMMUTABLE)]
        private \DateTimeImmutable $reminderTime,
    ) {
    }

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getDailyGoal(): int
    {
        return $this->dailyGoal;
    }

    public function isReminderEnabled(): bool
    {
        return $this->reminderEnabled;
    }

    public function getReminderTime(): \DateTimeImmutable
    {
        return $this->reminderTime;
    }

    public function update(int $dailyGoal, bool $reminderEnabled, \DateTimeImmutable $reminderTime): void
    {
        $this->dailyGoal = $dailyGoal;
        $this->reminderEnabled = $reminderEnabled;
        $this->reminderTime = $reminderTime;
    }
}
