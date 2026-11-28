<?php

declare(strict_types=1);

namespace App\DDD\Modules\Import\ValueObject;

readonly class ParsedFlashcardEntry
{
    public function __construct(
        public ?string $categoryName,
        public string $question,
        public string $answer,
    ) {
    }
}
