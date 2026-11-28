<?php

declare(strict_types=1);

namespace App\Tests\Feature;

use Doctrine\ORM\EntityManagerInterface;
use Doctrine\ORM\Tools\SchemaTool;
use Symfony\Bundle\FrameworkBundle\KernelBrowser;
use Symfony\Bundle\FrameworkBundle\Test\WebTestCase;

final class FlashcardApiTest extends WebTestCase
{
    private KernelBrowser $client;

    protected function setUp(): void
    {
        $this->client = static::createClient();
        $em = static::getContainer()->get(EntityManagerInterface::class);
        $schemaTool = new SchemaTool($em);
        $metadata = $em->getMetadataFactory()->getAllMetadata();
        $schemaTool->dropSchema($metadata);
        $schemaTool->createSchema($metadata);
    }

    public function testCategoryFlashcardsTxtImportAndStudyFlow(): void
    {
        $this->client->jsonRequest('POST', '/api/categories', ['name' => 'Angielski B2']);
        self::assertResponseStatusCodeSame(201);
        $category = json_decode((string) $this->client->getResponse()->getContent(), true);
        self::assertSame('Angielski B2', $category['name']);

        $this->client->jsonRequest('POST', '/api/flashcards', [
            'categoryId' => $category['id'],
            'question' => 'Piece of cake',
            'answer' => 'Bułka z masłem',
        ]);
        self::assertResponseStatusCodeSame(201);

        $this->client->jsonRequest('POST', '/api/import/txt', [
            'content' => "# Temat: Niemiecki A1\nGuten Morgen ; Dzień dobry\nDanke ; Dzięki",
        ]);
        self::assertResponseStatusCodeSame(201);
        $importResult = json_decode((string) $this->client->getResponse()->getContent(), true);
        self::assertSame(2, $importResult['importedCount']);

        $this->client->request('GET', '/api/flashcards');
        self::assertResponseIsSuccessful();
        $allCards = json_decode((string) $this->client->getResponse()->getContent(), true);
        self::assertCount(3, $allCards);

        $this->client->request('GET', '/api/flashcards?categoryId='.$category['id']);
        $filtered = json_decode((string) $this->client->getResponse()->getContent(), true);
        self::assertCount(1, $filtered);

        $this->client->request('POST', '/api/study/learned');
        self::assertResponseIsSuccessful();
        $study = json_decode((string) $this->client->getResponse()->getContent(), true);
        self::assertSame(1, $study['learnedCount']);
        self::assertSame(10, $study['dailyGoal']);

        $this->client->jsonRequest('PUT', '/api/settings', [
            'dailyGoal' => 15,
            'reminderEnabled' => false,
            'reminderTime' => '09:30',
        ]);
        self::assertResponseIsSuccessful();
        $settings = json_decode((string) $this->client->getResponse()->getContent(), true);
        self::assertSame(15, $settings['dailyGoal']);
        self::assertFalse($settings['reminderEnabled']);
        self::assertSame('09:30', $settings['reminderTime']);
    }
}
