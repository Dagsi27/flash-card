<?php

declare(strict_types=1);

namespace App\DDD\Modules\Settings\UseCase;

use App\Entity\AppSettings;
use App\Repository\AppSettingsRepository;
use Doctrine\ORM\EntityManagerInterface;

class GetOrCreateSettingsUseCase
{
    public function __construct(
        private readonly AppSettingsRepository $appSettingsRepository,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function execute(): AppSettings
    {
        $settings = $this->appSettingsRepository->findSingleton();
        if ($settings !== null) {
            return $settings;
        }

        $settings = new AppSettings(
            AppSettings::DEFAULT_DAILY_GOAL,
            true,
            new \DateTimeImmutable(AppSettings::DEFAULT_REMINDER_TIME),
        );

        $this->entityManager->persist($settings);
        $this->entityManager->flush();

        return $settings;
    }
}
