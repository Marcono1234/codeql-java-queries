/**
 * Finds calls to the `java.math.BigDecimal(long)` constructor.
 * Prefer using the factory method `BigDecimal.valueOf(long)` instead which can
 * reuse objects for common numeric values.
 *
 * @kind problem
 * @id TODO
 */

import java

from ConstructorCall constructorCall
where
  constructorCall.getConstructedType().hasQualifiedName("java.math", "BigDecimal") and
  constructorCall.getConstructor().getSignature() = "BigDecimal(long)"
select constructorCall, "Prefer `BigDecimal.valueOf(long)`"
