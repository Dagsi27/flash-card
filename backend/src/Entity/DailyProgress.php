<?php

declare(strict_types=1);

namespace App\Entity;

use App\Repository\DailyProgressRepository;
use Doctrine\DBAL\Types\Types;
use Doctrine\ORM\Mapping as ORM;

#[ORM\Entity(repositoryClass: DailyProgressRepository::class)]
#[ORM\Table(name: 'daily_progress')]
#[ORM\UniqueConstraint(name: 'uniq_daily_progress_day', columns: ['day'])]
class DailyProgress
{
    #[ORM\Id]
    #[ORM\GeneratedValue]
    #[ORM\Column(type: Types::INTEGER)]
    private ?int $id = null;

    public function __construct(
        #[ORM\Column(type: Types::DATE_IMMUTABLE)]
        private \DateTimeImmutable $day,
        #[ORM\Column(type: Types::INTEGER)]
        private int $learnedCount = 0,
    ) {
    }

    public function getId(): ?int
    {
        return $this->id;
    }

    public function getDay(): \DateTimeImmutable
    {
        return $this->day;
    }

    public function getLearnedCount(): int
    {
        return $this->learnedCount;
    }

    public function registerLearned(): void
    {
        ++$this->learnedCount;
    }
}
