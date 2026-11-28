<?php

declare(strict_types=1);

namespace App\DDD\Modules\Study\UseCase;

use App\DDD\Modules\Settings\UseCase\GetOrCreateSettingsUseCase;
use App\Entity\DailyProgress;
use App\Repository\DailyProgressRepository;

class GetTodayStudyStatusUseCase
{
    public function __construct(
        private readonly DailyProgressRepository $dailyProgressRepository,
        private readonly GetOrCreateSettingsUseCase $getOrCreateSettingsUseCase,
    ) {
    }

    /**
     * @return array{day: string, learnedCount: int, dailyGoal: int}
     */
    public function execute(): array
    {
        $today = new \DateTimeImmutable('today');
        $progress = $this->dailyProgressRepository->findForDay($today);
        $settings = $this->getOrCreateSettingsUseCase->execute();

        return [
            'day' => $today->format('Y-m-d'),
            'learnedCount' => $progress instanceof DailyProgress ? $progress->getLearnedCount() : 0,
            'dailyGoal' => $settings->getDailyGoal(),
        ];
    }
}
