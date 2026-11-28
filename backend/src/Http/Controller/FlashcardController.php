<?php

declare(strict_types=1);

namespace App\Http\Controller;

use App\DDD\Modules\Flashcard\UseCase\CreateFlashcardUseCase;
use App\DDD\Modules\Flashcard\UseCase\DeleteFlashcardUseCase;
use App\DDD\Modules\Flashcard\UseCase\UpdateFlashcardUseCase;
use App\Entity\Flashcard;
use App\Http\Request\Flashcard\SaveFlashcardRequest;
use App\Repository\FlashcardRepository;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Attribute\MapRequestPayload;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/flashcards')]
class FlashcardController
{
    public function __construct(
        private readonly FlashcardRepository $flashcardRepository,
        private readonly CreateFlashcardUseCase $createFlashcardUseCase,
        private readonly UpdateFlashcardUseCase $updateFlashcardUseCase,
        private readonly DeleteFlashcardUseCase $deleteFlashcardUseCase,
    ) {
    }

    #[Route('', name: 'api_flashcards_list', methods: ['GET'])]
    public function list(Request $request): JsonResponse
    {
        $rawCategoryId = $request->query->get('categoryId');
        $categoryId = $rawCategoryId !== null && $rawCategoryId !== '' ? (int) $rawCategoryId : null;

        $flashcards = $this->flashcardRepository->findFiltered($categoryId);

        return new JsonResponse(array_map($this->serializeFlashcard(...), $flashcards));
    }

    #[Route('', name: 'api_flashcards_create', methods: ['POST'])]
    public function create(#[MapRequestPayload] SaveFlashcardRequest $request): JsonResponse
    {
        try {
            $flashcard = $this->createFlashcardUseCase->execute($request);
        } catch (\InvalidArgumentException $exception) {
            return new JsonResponse(['error' => $exception->getMessage()], Response::HTTP_BAD_REQUEST);
        }

        return new JsonResponse($this->serializeFlashcard($flashcard), Response::HTTP_CREATED);
    }

    #[Route('/{id}', name: 'api_flashcards_update', requirements: ['id' => '\d+'], methods: ['PUT'])]
    public function update(int $id, #[MapRequestPayload] SaveFlashcardRequest $request): JsonResponse
    {
        try {
            $flashcard = $this->updateFlashcardUseCase->execute($id, $request);
        } catch (\InvalidArgumentException $exception) {
            $status = $exception->getMessage() === 'flashcard_not_found'
                ? Response::HTTP_NOT_FOUND
                : Response::HTTP_BAD_REQUEST;

            return new JsonResponse(['error' => $exception->getMessage()], $status);
        }

        return new JsonResponse($this->serializeFlashcard($flashcard));
    }

    #[Route('/{id}', name: 'api_flashcards_delete', requirements: ['id' => '\d+'], methods: ['DELETE'])]
    public function delete(int $id): JsonResponse
    {
        try {
            $this->deleteFlashcardUseCase->execute($id);
        } catch (\InvalidArgumentException $exception) {
            return new JsonResponse(['error' => $exception->getMessage()], Response::HTTP_NOT_FOUND);
        }

        return new JsonResponse(null, Response::HTTP_NO_CONTENT);
    }

    /**
     * @return array{id: int|null, categoryId: int|null, categoryName: string, question: string, answer: string, createdAt: string, updatedAt: string}
     */
    private function serializeFlashcard(Flashcard $flashcard): array
    {
        return [
            'id' => $flashcard->getId(),
            'categoryId' => $flashcard->getCategory()->getId(),
            'categoryName' => $flashcard->getCategory()->getName(),
            'question' => $flashcard->getQuestion(),
            'answer' => $flashcard->getAnswer(),
            'createdAt' => $flashcard->getCreatedAt()->format(\DateTimeInterface::ATOM),
            'updatedAt' => $flashcard->getUpdatedAt()->format(\DateTimeInterface::ATOM),
        ];
    }
}
