<?php

declare(strict_types=1);

namespace App\Http\Request\Category;

use Symfony\Component\Validator\Constraints as Assert;

readonly class CreateCategoryRequest
{
    public function __construct(
        #[Assert\NotBlank]
        #[Assert\Length(max: 120)]
        public string $name,
    ) {
    }
}
