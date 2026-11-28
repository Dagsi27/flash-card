<?php

declare(strict_types=1);

namespace App\DDD\Modules\Settings\UseCase;

use App\Entity\AppSettings;
use App\Http\Request\Settings\UpdateSettingsRequest;
use Doctrine\ORM\EntityManagerInterface;

class UpdateSettingsUseCase
{
    public function __construct(
        private readonly GetOrCreateSettingsUseCase $getOrCreateSettingsUseCase,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function execute(UpdateSettingsRequest $request): AppSettings
    {
        $settings = $this->getOrCreateSettingsUseCase->execute();

        $settings->update(
            $request->dailyGoal,
            $request->reminderEnabled,
            new \DateTimeImmutable($request->reminderTime),
        );

        $this->entityManager->flush();

        return $settings;
    }
}
