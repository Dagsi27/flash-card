<?php

declare(strict_types=1);

namespace App\DDD\Modules\Flashcard\UseCase;

use App\Entity\Flashcard;
use App\Http\Request\Flashcard\SaveFlashcardRequest;
use App\Repository\CategoryRepository;
use App\Repository\FlashcardRepository;
use Doctrine\ORM\EntityManagerInterface;

class UpdateFlashcardUseCase
{
    public function __construct(
        private readonly FlashcardRepository $flashcardRepository,
        private readonly CategoryRepository $categoryRepository,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function execute(int $id, SaveFlashcardRequest $request): Flashcard
    {
        $flashcard = $this->flashcardRepository->find($id);
        if ($flashcard === null) {
            throw new \InvalidArgumentException('flashcard_not_found');
        }

        $category = $this->categoryRepository->find($request->categoryId);
        if ($category === null) {
            throw new \InvalidArgumentException('category_not_found');
        }

        $flashcard->update(
            $category,
            trim($request->question),
            trim($request->answer),
            new \DateTimeImmutable(),
        );

        $this->entityManager->flush();

        return $flashcard;
    }
}
