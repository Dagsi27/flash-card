<?php

declare(strict_types=1);

namespace App\Http\Request\Flashcard;

use Symfony\Component\Validator\Constraints as Assert;

readonly class SaveFlashcardRequest
{
    public function __construct(
        #[Assert\Positive]
        public int $categoryId,
        #[Assert\NotBlank]
        public string $question,
        #[Assert\NotBlank]
        public string $answer,
    ) {
    }
}
