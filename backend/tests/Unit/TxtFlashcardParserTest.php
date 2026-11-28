<?php

declare(strict_types=1);

namespace App\Tests\Unit;

use App\DDD\Modules\Import\Service\TxtFlashcardParser;
use PHPUnit\Framework\TestCase;

final class TxtFlashcardParserTest extends TestCase
{
    public function testParsesMultipleCategoriesAndSeparators(): void
    {
        $txt = <<<'TXT'
        First orphan ; Pierwsza bez nagłówka

        # Temat: Niemiecki A1
        Guten Morgen ; Dzień dobry
        Danke schön - Dziękuję bardzo

        # Historia
        Bitwa pod Grunwaldem ; 15 lipca 1410
        TXT;

        $entries = new TxtFlashcardParser()->parse($txt, 'Domyślna');

        self::assertCount(4, $entries);
        self::assertSame('Domyślna', $entries[0]->categoryName);
        self::assertSame('First orphan', $entries[0]->question);
        self::assertSame('Niemiecki A1', $entries[1]->categoryName);
        self::assertSame('Danke schön', $entries[2]->question);
        self::assertSame('Dziękuję bardzo', $entries[2]->answer);
        self::assertSame('Historia', $entries[3]->categoryName);
    }
}
