<?php

declare(strict_types=1);

namespace App\Http\Request\Import;

use Symfony\Component\Validator\Constraints as Assert;

readonly class ImportTxtRequest
{
    public function __construct(
        #[Assert\NotBlank]
        public string $content,
        public ?int $defaultCategoryId = null,
        public ?string $defaultCategoryName = null,
    ) {
    }
}
