<?php

declare(strict_types=1);

namespace App\Http\Controller;

use App\DDD\Modules\Settings\UseCase\GetOrCreateSettingsUseCase;
use App\DDD\Modules\Settings\UseCase\UpdateSettingsUseCase;
use App\Http\Request\Settings\UpdateSettingsRequest;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpKernel\Attribute\MapRequestPayload;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/settings')]
class SettingsController
{
    public function __construct(
        private readonly GetOrCreateSettingsUseCase $getOrCreateSettingsUseCase,
        private readonly UpdateSettingsUseCase $updateSettingsUseCase,
    ) {
    }

    #[Route('', name: 'api_settings_get', methods: ['GET'])]
    public function get(): JsonResponse
    {
        $settings = $this->getOrCreateSettingsUseCase->execute();

        return new JsonResponse([
            'dailyGoal' => $settings->getDailyGoal(),
            'reminderEnabled' => $settings->isReminderEnabled(),
            'reminderTime' => $settings->getReminderTime()->format('H:i'),
        ]);
    }

    #[Route('', name: 'api_settings_update', methods: ['PUT'])]
    public function update(#[MapRequestPayload] UpdateSettingsRequest $request): JsonResponse
    {
        $settings = $this->updateSettingsUseCase->execute($request);

        return new JsonResponse([
            'dailyGoal' => $settings->getDailyGoal(),
            'reminderEnabled' => $settings->isReminderEnabled(),
            'reminderTime' => $settings->getReminderTime()->format('H:i'),
        ]);
    }
}
