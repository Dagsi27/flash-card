<?php

declare(strict_types=1);

namespace App\DDD\Modules\Import\Service;

use App\DDD\Modules\Import\ValueObject\ParsedFlashcardEntry;

class TxtFlashcardParser
{
    /**
     * @return list<ParsedFlashcardEntry>
     */
    public function parse(string $content, ?string $defaultCategoryName = null): array
    {
        $normalized = str_replace(["\r\n", "\r"], "\n", $content);
        if (str_starts_with($normalized, "\xEF\xBB\xBF")) {
            $normalized = substr($normalized, 3);
        }

        $lines = explode("\n", $normalized);
        $currentCategory = $defaultCategoryName !== null && trim($defaultCategoryName) !== ''
            ? trim($defaultCategoryName)
            : null;
        $entries = [];

        foreach ($lines as $rawLine) {
            $line = trim($rawLine);
            if ($line === '') {
                continue;
            }

            if (str_starts_with($line, '#')) {
                $headerBody = trim(ltrim($line, '#'));
                if (preg_match('/^(?:temat|kategoria|category|topic)\s*:\s*(.+)$/iu', $headerBody, $matches) === 1) {
                    $headerBody = trim($matches[1]);
                }

                if ($headerBody !== '') {
                    $currentCategory = $headerBody;
                }
                continue;
            }

            $parts = $this->splitQuestionAndAnswer($line);
            if ($parts === null) {
                continue;
            }

            [$question, $answer] = $parts;
            if ($question === '' || $answer === '') {
                continue;
            }

            $entries[] = new ParsedFlashcardEntry($currentCategory, $question, $answer);
        }

        return $entries;
    }

    /**
     * @return array{0: string, 1: string}|null
     */
    private function splitQuestionAndAnswer(string $line): ?array
    {
        if (str_contains($line, ';')) {
            [$question, $answer] = explode(';', $line, 2);

            return [trim($question), trim($answer)];
        }

        if (str_contains($line, "\t")) {
            [$question, $answer] = explode("\t", $line, 2);

            return [trim($question), trim($answer)];
        }

        foreach ([' - ', ' – ', ' — '] as $dashSeparator) {
            if (str_contains($line, $dashSeparator)) {
                [$question, $answer] = explode($dashSeparator, $line, 2);

                return [trim($question), trim($answer)];
            }
        }

        if (str_contains($line, '-')) {
            [$question, $answer] = explode('-', $line, 2);

            return [trim($question), trim($answer)];
        }

        return null;
    }
}
