<?php

declare(strict_types=1);

namespace Database\DataFixtures;

use App\DDD\Modules\Category\UseCase\CreateCategoryUseCase;
use App\DDD\Modules\Flashcard\UseCase\CreateFlashcardUseCase;
use App\DDD\Modules\Settings\UseCase\GetOrCreateSettingsUseCase;
use App\Http\Request\Category\CreateCategoryRequest;
use App\Http\Request\Flashcard\SaveFlashcardRequest;
use Doctrine\Bundle\FixturesBundle\Fixture;
use Doctrine\Persistence\ObjectManager;

class AppFixtures extends Fixture
{
    public function __construct(
        private readonly CreateCategoryUseCase $createCategoryUseCase,
        private readonly CreateFlashcardUseCase $createFlashcardUseCase,
        private readonly GetOrCreateSettingsUseCase $getOrCreateSettingsUseCase,
    ) {
    }

    public function load(ObjectManager $manager): void
    {
        $this->getOrCreateSettingsUseCase->execute();

        $english = $this->createCategoryUseCase->execute(new CreateCategoryRequest('Angielski B2'));
        $history = $this->createCategoryUseCase->execute(new CreateCategoryRequest('Historia'));
        $german = $this->createCategoryUseCase->execute(new CreateCategoryRequest('Niemiecki A1'));

        $cards = [
            [$english->getId(), 'Hit the nail on the head', 'Trafić w samo sedno sprawy / mieć stuprocentową rację'],
            [$english->getId(), 'Piece of cake', 'Coś dziecinnie łatwego, bułka z masłem'],
            [$english->getId(), 'Once in a blue moon', 'Bardzo rzadko, od wielkiego dzwonu'],
            [$english->getId(), 'Break the ice', 'Przełamać pierwsze lody'],
            [$history->getId(), 'Bitwa pod Grunwaldem (data)', '15 lipca 1410 roku'],
            [$history->getId(), 'Chrzest Polski (rok)', '966 rok'],
            [$history->getId(), 'Uchwalenie Konstytucji 3 maja', '3 maja 1791 roku'],
            [$german->getId(), 'Guten Morgen', 'Dzień dobry (rano)'],
            [$german->getId(), 'Danke schön', 'Dziękuję bardzo'],
            [$german->getId(), 'Auf Wiedersehen', 'Do widzenia'],
        ];

        foreach ($cards as [$categoryId, $question, $answer]) {
            if ($categoryId === null) {
                continue;
            }
            $this->createFlashcardUseCase->execute(
                new SaveFlashcardRequest($categoryId, $question, $answer),
            );
        }
    }
}
