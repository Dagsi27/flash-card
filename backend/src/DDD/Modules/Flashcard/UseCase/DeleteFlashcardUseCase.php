<?php

declare(strict_types=1);

namespace App\DDD\Modules\Flashcard\UseCase;

use App\Repository\FlashcardRepository;
use Doctrine\ORM\EntityManagerInterface;

class DeleteFlashcardUseCase
{
    public function __construct(
        private readonly FlashcardRepository $flashcardRepository,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function execute(int $id): void
    {
        $flashcard = $this->flashcardRepository->find($id);
        if ($flashcard === null) {
            throw new \InvalidArgumentException('flashcard_not_found');
        }

        $this->entityManager->remove($flashcard);
        $this->entityManager->flush();
    }
}
