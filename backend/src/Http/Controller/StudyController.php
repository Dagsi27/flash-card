<?php

declare(strict_types=1);

namespace App\Http\Controller;

use App\DDD\Modules\Study\UseCase\GetTodayStudyStatusUseCase;
use App\DDD\Modules\Study\UseCase\MarkFlashcardLearnedUseCase;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/study')]
class StudyController
{
    public function __construct(
        private readonly GetTodayStudyStatusUseCase $getTodayStudyStatusUseCase,
        private readonly MarkFlashcardLearnedUseCase $markFlashcardLearnedUseCase,
    ) {
    }

    #[Route('/today', name: 'api_study_today', methods: ['GET'])]
    public function today(): JsonResponse
    {
        return new JsonResponse($this->getTodayStudyStatusUseCase->execute());
    }

    #[Route('/learned', name: 'api_study_learned', methods: ['POST'])]
    public function markLearned(): JsonResponse
    {
        return new JsonResponse($this->markFlashcardLearnedUseCase->execute());
    }
}
