<?php

declare(strict_types=1);

namespace App\Http\Controller;

use App\DDD\Modules\Import\UseCase\ImportTxtUseCase;
use App\Entity\Flashcard;
use App\Http\Request\Import\ImportTxtRequest;
use Symfony\Component\HttpFoundation\File\UploadedFile;
use Symfony\Component\HttpFoundation\JsonResponse;
use Symfony\Component\HttpFoundation\Request;
use Symfony\Component\HttpFoundation\Response;
use Symfony\Component\Routing\Attribute\Route;

#[Route('/api/import')]
class ImportController
{
    public function __construct(
        private readonly ImportTxtUseCase $importTxtUseCase,
    ) {
    }

    #[Route('/txt', name: 'api_import_txt', methods: ['POST'])]
    public function importTxt(Request $request): JsonResponse
    {
        $content = null;
        $defaultCategoryId = null;
        $defaultCategoryName = null;

        $uploadedFile = $request->files->get('file');
        if ($uploadedFile instanceof UploadedFile) {
            $content = (string) file_get_contents($uploadedFile->getPathname());
            $rawCatId = $request->request->get('defaultCategoryId');
            $defaultCategoryId = $rawCatId !== null && $rawCatId !== '' ? (int) $rawCatId : null;
            $rawCatName = $request->request->get('defaultCategoryName');
            $defaultCategoryName = is_string($rawCatName) ? $rawCatName : null;
        } else {
            $payload = json_decode($request->getContent(), true);
            if (is_array($payload)) {
                $content = isset($payload['content']) && is_string($payload['content']) ? $payload['content'] : null;
                $defaultCategoryId = isset($payload['defaultCategoryId']) ? (int) $payload['defaultCategoryId'] : null;
                $defaultCategoryName = isset($payload['defaultCategoryName']) && is_string($payload['defaultCategoryName'])
                    ? $payload['defaultCategoryName']
                    : null;
            }
        }

        if ($content === null || trim($content) === '') {
            return new JsonResponse(['error' => 'txt_content_required'], Response::HTTP_BAD_REQUEST);
        }

        try {
            $result = $this->importTxtUseCase->execute(
                new ImportTxtRequest($content, $defaultCategoryId, $defaultCategoryName),
            );
        } catch (\InvalidArgumentException $exception) {
            return new JsonResponse(['error' => $exception->getMessage()], Response::HTTP_BAD_REQUEST);
        }

        return new JsonResponse([
            'importedCount' => $result['importedCount'],
            'categories' => $result['categories'],
            'flashcards' => array_map(
                static fn (Flashcard $flashcard): array => [
                    'id' => $flashcard->getId(),
                    'categoryId' => $flashcard->getCategory()->getId(),
                    'categoryName' => $flashcard->getCategory()->getName(),
                    'question' => $flashcard->getQuestion(),
                    'answer' => $flashcard->getAnswer(),
                ],
                $result['flashcards'],
            ),
        ], Response::HTTP_CREATED);
    }
}
