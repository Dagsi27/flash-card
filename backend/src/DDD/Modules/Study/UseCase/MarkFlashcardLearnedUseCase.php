<?php

declare(strict_types=1);

namespace App\DDD\Modules\Study\UseCase;

use App\DDD\Modules\Settings\UseCase\GetOrCreateSettingsUseCase;
use App\Entity\DailyProgress;
use App\Repository\DailyProgressRepository;
use Doctrine\ORM\EntityManagerInterface;

class MarkFlashcardLearnedUseCase
{
    public function __construct(
        private readonly DailyProgressRepository $dailyProgressRepository,
        private readonly GetOrCreateSettingsUseCase $getOrCreateSettingsUseCase,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    /**
     * @return array{day: string, learnedCount: int, dailyGoal: int}
     */
    public function execute(): array
    {
        $today = new \DateTimeImmutable('today');
        $progress = $this->dailyProgressRepository->findForDay($today);

        if ($progress === null) {
            $progress = new DailyProgress($today, 0);
            $this->entityManager->persist($progress);
        }

        $progress->registerLearned();
        $this->entityManager->flush();

        $settings = $this->getOrCreateSettingsUseCase->execute();

        return [
            'day' => $today->format('Y-m-d'),
            'learnedCount' => $progress->getLearnedCount(),
            'dailyGoal' => $settings->getDailyGoal(),
        ];
    }
}
