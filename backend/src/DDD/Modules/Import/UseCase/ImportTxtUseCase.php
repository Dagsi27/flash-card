<?php

declare(strict_types=1);

namespace App\DDD\Modules\Import\UseCase;

use App\DDD\Modules\Import\Service\TxtFlashcardParser;
use App\Entity\Category;
use App\Entity\Flashcard;
use App\Http\Request\Import\ImportTxtRequest;
use App\Repository\CategoryRepository;
use Doctrine\ORM\EntityManagerInterface;

class ImportTxtUseCase
{
    private const string FALLBACK_CATEGORY_NAME = 'Ogólne';

    public function __construct(
        private readonly TxtFlashcardParser $txtFlashcardParser,
        private readonly CategoryRepository $categoryRepository,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    /**
     * @return array{importedCount: int, categories: list<string>, flashcards: list<Flashcard>}
     */
    public function execute(ImportTxtRequest $request): array
    {
        $defaultCategory = null;
        if ($request->defaultCategoryId !== null) {
            $defaultCategory = $this->categoryRepository->find($request->defaultCategoryId);
        }

        $fallbackName = $defaultCategory?->getName()
            ?? ($request->defaultCategoryName !== null && trim($request->defaultCategoryName) !== ''
                ? trim($request->defaultCategoryName)
                : self::FALLBACK_CATEGORY_NAME);

        $parsedEntries = $this->txtFlashcardParser->parse($request->content, $fallbackName);
        if ($parsedEntries === []) {
            throw new \InvalidArgumentException('txt_no_valid_flashcards_found');
        }

        $categoryCache = [];
        if ($defaultCategory !== null) {
            $categoryCache[mb_strtolower($defaultCategory->getName())] = $defaultCategory;
        }

        $now = new \DateTimeImmutable();
        $createdFlashcards = [];
        $usedCategories = [];

        foreach ($parsedEntries as $entry) {
            $categoryName = $entry->categoryName ?? $fallbackName;
            $lookupKey = mb_strtolower($categoryName);

            if (!isset($categoryCache[$lookupKey])) {
                $existing = $this->categoryRepository->findOneByNameInsensitive($categoryName);
                if ($existing === null) {
                    $existing = new Category($categoryName, $now);
                    $this->entityManager->persist($existing);
                }
                $categoryCache[$lookupKey] = $existing;
            }

            $category = $categoryCache[$lookupKey];
            $usedCategories[$category->getName()] = true;

            $flashcard = new Flashcard(
                $category,
                $entry->question,
                $entry->answer,
                $now,
                $now,
            );

            $this->entityManager->persist($flashcard);
            $createdFlashcards[] = $flashcard;
        }

        $this->entityManager->flush();

        return [
            'importedCount' => count($createdFlashcards),
            'categories' => array_keys($usedCategories),
            'flashcards' => $createdFlashcards,
        ];
    }
}
