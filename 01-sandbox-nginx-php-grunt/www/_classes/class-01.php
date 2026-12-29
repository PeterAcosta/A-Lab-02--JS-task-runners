<?php /*! test.local - 29-12-2026 */

declare(strict_types=1);
class Calculator
{
public function sum(int|float $a, int|float $b): int|float
{
return $a + $b;
}
}