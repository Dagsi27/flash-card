<?php

declare(strict_types=1);

namespace App\DDD\Modules\Flashcard\UseCase;

use App\Entity\Flashcard;
use App\Http\Request\Flashcard\SaveFlashcardRequest;
use App\Repository\CategoryRepository;
use Doctrine\ORM\EntityManagerInterface;

class CreateFlashcardUseCase
{
    public function __construct(
        private readonly CategoryRepository $categoryRepository,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function execute(SaveFlashcardRequest $request): Flashcard
    {
        $category = $this->categoryRepository->find($request->categoryId);
        if ($category === null) {
            throw new \InvalidArgumentException('category_not_found');
        }

        $now = new \DateTimeImmutable();
        $flashcard = new Flashcard(
            $category,
            trim($request->question),
            trim($request->answer),
            $now,
            $now,
        );

        $this->entityManager->persist($flashcard);
        $this->entityManager->flush();

        return $flashcard;
    }
}
