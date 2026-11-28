<?php

declare(strict_types=1);

namespace App\Http\Controller;

use App\DDD\Modules\Category\UseCase\CreateCategoryUseCase;
use App\Http\Request\Category\CreateCategoryRequest;
use App\Repository\CategoryRepository;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\HttpKernel\Attribute\MapRequestPayload;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/categories')]
class CategoryController
{
    public function __construct(
        private readonly CategoryRepository $categoryRepository,
        private readonly CreateCategoryUseCase $createCategoryUseCase,
    ) {
    }

    #[Route('', name: 'api_categories_list', methods: ['GET'])]
    public function list(): JsonResponse
    {
        return new JsonResponse($this->categoryRepository->findAllWithCounts());
    }

    #[Route('', name: 'api_categories_create', methods: ['POST'])]
    public function create(#[MapRequestPayload] CreateCategoryRequest $request): JsonResponse
    {
        $category = $this->createCategoryUseCase->execute($request);

        return new JsonResponse([
            'id' => $category->getId(),
            'name' => $category->getName(),
            'flashcardCount' => 0,
        ], Response::HTTP_CREATED);
    }
}
