<?php

declare(strict_types=1);

namespace App\Repository;

use App\Entity\DailyProgress;
use Doctrine\Bundle\DoctrineBundle\Repository\ServiceEntityRepository;
use Doctrine\Persistence\ManagerRegistry;

/**
 * @extends ServiceEntityRepository<DailyProgress>
 */
class DailyProgressRepository extends ServiceEntityRepository
{
    public function __construct(ManagerRegistry $registry)
    {
        parent::__construct($registry, DailyProgress::class);
    }

    public function findForDay(\DateTimeImmutable $day): ?DailyProgress
    {
        return $this->findOneBy(['day' => $day]);
    }
}
