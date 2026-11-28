<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\Flashcard;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<Flashcard>
 */
class FlashcardRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, Flashcard::class);
    }

    /**
     * @return list<Flashcard>
     */
    public function findFiltered(?int $categoryId = null): array
    {
        $qb = $this->createQueryBuilder('f')
            ->innerJoin('f.category', 'c')
            ->addSelect('c')
            ->orderBy('f.id', 'DESC');

        if ($categoryId !== null) {
            $qb->andWhere('c.id = :categoryId')
                ->setParameter('categoryId', $categoryId);
        }

        return $qb->getQuery()->getResult();
    }
}
