<?php

declare(strict_types=1);

namespace App\DDD\Modules\Category\UseCase;

use App\Entity\Category;
use App\Http\Request\Category\CreateCategoryRequest;
use App\Repository\CategoryRepository;
use Doctrine\ORM\EntityManagerInterface;

class CreateCategoryUseCase
{
    public function __construct(
        private readonly CategoryRepository $categoryRepository,
        private readonly EntityManagerInterface $entityManager,
    ) {
    }

    public function execute(CreateCategoryRequest $request): Category
    {
        $normalizedName = trim($request->name);
        if ($normalizedName === '') {
            throw new \InvalidArgumentException('category_name_required');
        }

        $existing = $this->categoryRepository->findOneByNameInsensitive($normalizedName);
        if ($existing !== null) {
            return $existing;
        }

        $category = new Category($normalizedName, new \DateTimeImmutable());

        $this->entityManager->persist($category);
        $this->entityManager->flush();

        return $category;
    }
}
