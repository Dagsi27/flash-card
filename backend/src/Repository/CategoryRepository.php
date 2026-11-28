<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Category;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<Category>
 */
class CategoryRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, Category::class);
    }

    public function findOneByNameInsensitive(string $name): ?Category
    {
        return $this->createQueryBuilder('c')
            ->where('LOWER(c.name) = LOWER(:name)')
            ->setParameter('name', trim($name))
            ->setMaxResults(1)
            ->getQuery()
            ->getOneOrNullResult();
    }

    /**
     * @return list<array{id: int, name: string, flashcardCount: int}>
     */
    public function findAllWithCounts(): array
    {
        $rows = $this->getEntityManager()->createQuery(
            'SELECT c.id AS id, c.name AS name, COUNT(f.id) AS flashcardCount
             FROM App\Entity\Category c
             LEFT JOIN App\Entity\Flashcard f WITH f.category = c
             GROUP BY c.id, c.name
             ORDER BY c.name ASC'
        )->getArrayResult();

        return array_map(
            static fn (array $row): array => [
                'id' => (int) $row['id'],
                'name' => (string) $row['name'],
                'flashcardCount' => (int) $row['flashcardCount'],
            ],
            $rows
        );
    }
}
