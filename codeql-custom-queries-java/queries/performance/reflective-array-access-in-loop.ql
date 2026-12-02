/**
 * Finds code which uses the `get` and `set` methods of `java.lang.reflect.Array` to
 * access array elements in a loop.
 *
 * Such code can be inefficient, especially if the code runs very often. Instead,
 * it might be worth checking for the exact array type with `instanceof` and
 * for common array types (e.g. `Object[]` and subclasses, `int[]`, `long[]`)
 * writing dedicated code which performs regular array access.
 * For example:
 * ```java
 * Object array = ...;
 * if (array instanceof int[]) {
 *     for (int element : (int[]) array) {
 *         process(element);
 *     }
 * } else {
 *     // Unoptimized fallback for less common array types
 *     for (int i = 0, length = Array.getLength(array); i < length; i++) {
 *         process(Array.get(array, i));
 *     }
 * }
 * ```
 *
 * However, the performance should be measured to ensure that the code change
 * (and possibly increased verbosity) is really worth it.
 *
 * Inspired by https://github.com/google/gson/pull/3187
 *
 * @kind problem
 * @id TODO
 */

import java

class ArrayAccessMethod extends Method {
  ArrayAccessMethod() {
    getDeclaringType().hasQualifiedName("java.lang.reflect", "Array") and
    getName().startsWith(["get", "set"]) and
    // Check parameters to avoid matching unrelated methods (currently only `getLength`)
    // First parameter is the array
    getParameterType(0) instanceof TypeObject and
    // Second parameter is the index
    getParameterType(1).hasName("int")
  }
}

from MethodCall arrayAccess, LoopStmt loop
where
  arrayAccess.getMethod() instanceof ArrayAccessMethod and
  arrayAccess.getAnEnclosingStmt() = loop
// Note: If necessary could restrict this further by checking that loop condition or update references
//   array index var; but not worth it because there are currently not that many false positives?
//   And risks introducing false negatives, e.g. for code which copies into array and which only increments
//   index within loop body, and also need to account for index expression being increment (`Array.set(..., i++)`)
select arrayAccess, "Reflective array access in $@ can be inefficient", loop, "loop"
