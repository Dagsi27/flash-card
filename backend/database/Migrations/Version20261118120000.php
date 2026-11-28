<?php

declare(strict_types=1);

namespace Database\Migrations;

use Doctrine\DBAL\Schema\Schema;
use Doctrine\Migrations\AbstractMigration;

final class Version20261118120000 extends AbstractMigration
{
    public function getDescription(): string
    {
        return 'Initial flashcards schema';
    }

    public function up(Schema $schema): void
    {
        $this->addSql('CREATE TABLE category (
            id INT AUTO_INCREMENT NOT NULL,
            name VARCHAR(120) NOT NULL,
            created_at DATETIME NOT NULL COMMENT \'(DC2Type:datetime_immutable)\',
            UNIQUE INDEX uniq_category_name (name),
            PRIMARY KEY(id)
        ) DEFAULT CHARACTER SET utf8mb4 COLLATE `utf8mb4_unicode_ci` ENGINE = InnoDB');

        $this->addSql('CREATE TABLE flashcard (
            id INT AUTO_INCREMENT NOT NULL,
            category_id INT NOT NULL,
            question LONGTEXT NOT NULL,
            answer LONGTEXT NOT NULL,
            created_at DATETIME NOT NULL COMMENT \'(DC2Type:datetime_immutable)\',
            updated_at DATETIME NOT NULL COMMENT \'(DC2Type:datetime_immutable)\',
            INDEX idx_flashcard_category (category_id),
            PRIMARY KEY(id),
            CONSTRAINT fk_flashcard_category FOREIGN KEY (category_id) REFERENCES category (id) ON DELETE CASCADE
        ) DEFAULT CHARACTER SET utf8mb4 COLLATE `utf8mb4_unicode_ci` ENGINE = InnoDB');

        $this->addSql('CREATE TABLE daily_progress (
            id INT AUTO_INCREMENT NOT NULL,
            day DATE NOT NULL COMMENT \'(DC2Type:date_immutable)\',
            learned_count INT NOT NULL,
            UNIQUE INDEX uniq_daily_progress_day (day),
            PRIMARY KEY(id)
        ) DEFAULT CHARACTER SET utf8mb4 COLLATE `utf8mb4_unicode_ci` ENGINE = InnoDB');

        $this->addSql('CREATE TABLE app_settings (
            id INT AUTO_INCREMENT NOT NULL,
            daily_goal INT NOT NULL,
            reminder_enabled TINYINT(1) NOT NULL,
            reminder_time TIME NOT NULL COMMENT \'(DC2Type:time_immutable)\',
            PRIMARY KEY(id)
        ) DEFAULT CHARACTER SET utf8mb4 COLLATE `utf8mb4_unicode_ci` ENGINE = InnoDB');
    }

    public function down(Schema $schema): void
    {
        $this->addSql('DROP TABLE flashcard');
        $this->addSql('DROP TABLE category');
        $this->addSql('DROP TABLE daily_progress');
        $this->addSql('DROP TABLE app_settings');
    }
}
