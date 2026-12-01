///|
/// Immutable multiset (bag) implementation supporting efficient structural sharing.
/// 
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::new_empty" {
  let set = ImmutableMultiset::new()
  assert_eq(set.size(), 0)
  assert_eq(set.is_empty(), true)
  assert_eq(set.count(42), 0)
}

///|
/// ```
pub struct ImmutableMultiset[T] {
  map : @sorted_map.SortedMap[T, Int32]
  size : Int32
}

///|
/// Returns true if the multiset contains the given item.
///
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::contains" {
  let set = ImmutableMultiset::new().add(1).add(2, times=3)
  assert_eq(set.contains(1), true)
  assert_eq(set.contains(2), true)
}

///|
/// ```
pub fn[T : Compare] ImmutableMultiset::contains(
  self : ImmutableMultiset[T],
  item : T,
) -> Bool {
  self.map.contains(item)
}

///|
/// Creates a new empty multiset.
///
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::new" {
  let set : ImmutableMultiset[Int32] = ImmutableMultiset::new()
  assert_eq(set.is_empty(), true)
}

///|
/// ```
pub fn[T] ImmutableMultiset::new() -> ImmutableMultiset[T] {
  { map: @sorted_map.empty(), size: 0, }
}

///|
/// Creates a new empty multiset.
pub fn[T] new() -> ImmutableMultiset[T] {
  ImmutableMultiset::new()
}

///|
/// Returns the number of occurrences of an item in the multiset.
///
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::count" {
  let set = ImmutableMultiset::new().add(1).add(2, times=3)
  assert_eq(set.count(1), 1)
  assert_eq(set.count(2), 3)
}

///|
/// ```
#alias("_[_]")
pub fn[T : Compare] ImmutableMultiset::count(
  self : ImmutableMultiset[T],
  item : T,
) -> Int32 {
  self.map.get(item).unwrap_or_else(fn() { 0 })
}

///|
/// Adds an item to the multiset. If it already exists, increments the count.
///
/// # Panics
/// Panics if `times < 1`.
///
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::add" {
  let set = ImmutableMultiset::new().add(1).add(2, times=3)
  assert_eq(set.count(1), 1)
}

///|
/// ```
pub fn[T : Compare] ImmutableMultiset::add(
  self : ImmutableMultiset[T],
  item : T,
  times~ : Int32 = 1,
) -> ImmutableMultiset[T] {
  if times < 1 {
    abort("times must be 1 or greater")
  }
  let element_count = self.count(item)
  {
    map: self.map.insert(item, element_count + times),
    size: self.size + times,
  }
}

///|
/// Sets the count of an item in the multiset, replacing any previous count.
///
/// # Panics
/// Panics if `times < 1`.
///
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::set" {
  let set = ImmutableMultiset::new().set(1, times=5)
  assert_eq(set.count(1), 5)
}

///|
/// ```
pub fn[T : Compare] ImmutableMultiset::set(
  self : ImmutableMultiset[T],
  item : T,
  times~ : Int32 = 1,
) -> ImmutableMultiset[T] {
  if times < 1 {
    abort("times must be 1 or greater")
  }
  let count = self.count(item)
  let new_size = if count == 0 {
    self.size + times
  } else {
    self.size - count + times
  }
  { map: self.map.insert(item, times), size: new_size, }
}

///|
/// Removes an item from the multiset.
///
/// # Panics
/// Panics if `times < 1`.
///
/// # Example:
/// 
/// ```moonbit
test "ImmutableMultiset::remove" {
  let set = ImmutableMultiset::new().add(1, times=3).remove(1)
  assert_eq(set.count(1), 2)
}

///|
/// ```
pub fn[T : Compare] ImmutableMultiset::remove(
  self : ImmutableMultiset[T],
  item : T,
  times~ : Int32 = 1,
) -> ImmutableMultiset[T] {
  if times < 1 {
    abort("times must be 1 or greater")
  }
  let element_count = self.count(item)
  if element_count > times {
    {
      map: self.map.insert(item, element_count - times),
      size: self.size - times,
    }
  } else {
    { map: self.map.remove(item), size: self.size - element_count, }
  }
}

///|
/// Removes all occurrences of an item from the multiset.
/// 
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::remove_all" {
///   let set = ImmutableMultiset::new().add(1, times=3).add(2, times=2)
///   let result = set.remove_all(1)
///   assert_eq(result.count(1), 0)
///   assert_eq(result.count(2), 2)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::remove_all(
  self : ImmutableMultiset[T],
  item : T,
) -> ImmutableMultiset[T] {
  if self.contains(item) {
    { map: self.map.remove(item), size: self.size - self.count(item), }
  } else {
    self
  }
}

///|
/// Returns the total number of elements in the multiset (including duplicates).
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::size" {
///   let set = ImmutableMultiset::new().add(1, times=3).add(2, times=2)
///   assert_eq(set.size(), 5)
/// }
/// ```
pub fn[T] ImmutableMultiset::size(self : ImmutableMultiset[T]) -> Int32 {
  self.size
}

///|
/// Returns true if the multiset is empty.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::is_empty" {
///   let set = ImmutableMultiset::new()
///   assert_eq(set.is_empty(), true)
/// }
/// ```
pub fn[T] ImmutableMultiset::is_empty(self : ImmutableMultiset[T]) -> Bool {
  self.size == 0
}

// Two multisets operations

///|
/// Returns the intersection of two multisets. For each item, the minimum count is taken.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::intersection" {
///   let set1 = ImmutableMultiset::new().add(1, times=2).add(2, times=3)
///   let set2 = ImmutableMultiset::new()
///     .add(1, times=1)
///     .add(2, times=2)
///     .add(3, times=1)
///   let result = set1.intersection(set2)
///   assert_eq(result.count(1), 1)
///   assert_eq(result.count(2), 2)
///   assert_eq(result.count(3), 0)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::intersection(
  self : ImmutableMultiset[T],
  other : ImmutableMultiset[T],
) -> ImmutableMultiset[T] {
  let new_set = if self.size() > other.size() {
    let mut new_set = other
    for item, count in other.iter2() {
      let self_count = self.count(item)
      if self_count > 0 {
        let min_count = @cmp.minimum(count, self_count)
        new_set = new_set.set(item, times=min_count)
      } else {
        new_set = new_set.remove(item)
      }
    }
    new_set
  } else {
    let mut new_set = self
    for item, count in self.iter2() {
      let other_count = other.count(item)
      if other_count > 0 {
        let min_count = @cmp.minimum(count, other_count)
        new_set = new_set.set(item, times=min_count)
      } else {
        new_set = new_set.remove(item)
      }
    }
    new_set
  }
  new_set
}

///|
/// Returns the difference of two multisets. For each item, the difference of counts is taken.
/// If the count in the first multiset is less than or equal to the second, the item is removed.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::difference" {
///   let set1 = ImmutableMultiset::new().add(1, times=2).add(2, times=3)
///   let set2 = ImmutableMultiset::new()
///     .add(1, times=1)
///     .add(2, times=2)
///     .add(3, times=1)
///   let result = set1.difference(set2)
///   assert_eq(result.count(1), 1)
///   assert_eq(result.count(2), 1)
///   assert_eq(result.count(3), 0)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::difference(
  self : ImmutableMultiset[T],
  other : ImmutableMultiset[T],
) -> ImmutableMultiset[T] {
  let mut new_set = self
  for item, count in self.iter2() {
    let other_count = other.count(item)
    if other_count > 0 {
      if count > other_count {
        new_set = new_set.remove(item, times=other_count)
      } else {
        new_set = new_set.remove_all(item)
      }
    }
  }
  new_set
}

///|
/// Returns the union of two multisets. For each item, the sum of counts is taken.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::sum" {
///   let set1 = ImmutableMultiset::new().add(1, times=2).add(2, times=3)
///   let set2 = ImmutableMultiset::new()
///     .add(1, times=1)
///     .add(2, times=2)
///     .add(3, times=1)
///   let result = set1.sum(set2)
///   assert_eq(result.count(1), 3)
///   assert_eq(result.count(2), 5)
///   assert_eq(result.count(3), 1)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::sum(
  self : ImmutableMultiset[T],
  other : ImmutableMultiset[T],
) -> ImmutableMultiset[T] {
  let new_set = if self.size() > other.size() {
    let mut new_set = self
    for item, count in other.iter2() {
      new_set = self.add(item, times=count)
    }
    new_set
  } else {
    let mut new_set = other
    for item, count in self.iter2() {
      new_set = new_set.add(item, times=count)
    }
    new_set
  }
  new_set
}

///|
/// Returns the union of two multisets. For each item, the maximum count is taken.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::union" {
///   let set1 = ImmutableMultiset::new().add(1).add(2).add(2)
///   let set2 = ImmutableMultiset::new().add(2).add(3, times=4).add(3)
///   let result = set1.union(set2)
///   assert_eq(result.count(1), 1)
///   assert_eq(result.count(2), 3)
///   assert_eq(result.count(3), 5)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::union(
  self : ImmutableMultiset[T],
  other : ImmutableMultiset[T],
) -> ImmutableMultiset[T] {
  let new_set = if self.size() > other.size() {
    let mut new_set = self
    for item, count in other.iter2() {
      new_set = new_set.set(item, times=@cmp.maximum(count, self.count(item)))
    }
    new_set
  } else {
    let mut new_set = other
    for item, count in self.iter2() {
      new_set = new_set.set(item, times=@cmp.maximum(count, other.count(item)))
    }
    new_set
  }
  new_set
}

///|
/// Returns all distinct elements in the multiset (ignoring counts).
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::elems" {
///   let set = ImmutableMultiset::new().add(1, times=2).add(2)
///   let elems = set.elems().collect()
///   assert_eq(elems.contains(1), true)
///   assert_eq(elems.contains(2), true)
/// }
/// ```
pub fn[T] ImmutableMultiset::elems(self : ImmutableMultiset[T]) -> Iter[T] {
  self.map.keys()
}

///|
/// Returns a new multiset where the count of each element is updated by applying `f` to its current count.
/// Elements are passed to `f` in increasing order according to their type's ordering.
/// 
/// # Panics
/// Panics if `f` returns a non-positive value for any element.
/// 
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::map" {
///   let set = ImmutableMultiset::new().add(1, times=2).add(2)
///   let mapped = set.map(fn(count) { count * 2 })
///   assert_eq(mapped.count(1), 4)
///   assert_eq(mapped.count(2), 2)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::map(
  self : ImmutableMultiset[T],
  f : (Int32) -> Int32,
) -> ImmutableMultiset[T] {
  let mut new_set = self
  for item, count in self.iter2() {
    new_set = new_set.set(item, times=f(count))
  }
  new_set
}

///|
/// Returns a new multiset where the count of each element is updated by applying `f` to the element and its current count.
/// Elements are passed to `f` in increasing order according to their type's ordering.
/// 
/// # Panics
/// Panics if `f` returns a non-positive value for any element.
/// 
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::mapi" {
///   let set = ImmutableMultiset::new().add(1, times=2).add(2)
///   let mapped = set.mapi(fn(item, count) {
///     if item == 1 {
///       count + 1
///     } else {
///       count
///     }
///   })
///   assert_eq(mapped.count(1), 3)
///   assert_eq(mapped.count(2), 1)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::mapi(
  self : ImmutableMultiset[T],
  f : (T, Int32) -> Int32,
) -> ImmutableMultiset[T] {
  let mut new_set = self
  for item, count in self.iter2() {
    new_set = new_set.set(item, times=f(item, count))
  }
  new_set
}

///|
/// Returns a new multiset containing only elements whose count satisfies the predicate `f`.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::filter" {
///   let set = ImmutableMultiset::new().add(1, times=2).add(2)
///   let filtered = set.filter(fn(count) { count > 1 })
///   assert_eq(filtered.count(1), 2)
///   assert_eq(filtered.count(2), 0)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::filter(
  self : ImmutableMultiset[T],
  f : (Int32) -> Bool,
) -> ImmutableMultiset[T] {
  let mut new_set = self
  for item, count in self.iter2() {
    if f(count) {
      new_set = new_set.set(item, times=count)
    } else {
      new_set = new_set.remove(item)
    }
  }
  new_set
}

///|
/// Returns a new multiset containing only elements for which the predicate `f(item, count)` returns true.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::filteri" {
///   let set = ImmutableMultiset::new().add(1, times=2).add(2)
///   let filtered = set.filteri(fn(item, count) { item == 1 && count > 1 })
///   assert_eq(filtered.count(1), 2)
///   assert_eq(filtered.count(2), 0)
/// }
/// ```
pub fn[T : Compare] ImmutableMultiset::filteri(
  self : ImmutableMultiset[T],
  f : (T, Int32) -> Bool,
) -> ImmutableMultiset[T] {
  let mut new_set = self
  for item, count in self.iter2() {
    if f(item, count) {
      new_set = new_set.set(item, times=count)
    } else {
      new_set = new_set.remove(item)
    }
  }
  new_set
}

///|
/// Returns an iterator over (element, count) pairs in the multiset.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::iter" {
///   let set = ImmutableMultiset::new().add(1, times=2).add(2)
///   for item, count in set.iter() {
///     assert_eq(item == 1 || item == 2, true)
///   }
/// }
/// ```
pub fn[T] ImmutableMultiset::iter(
  self : ImmutableMultiset[T],
) -> Iter[(T, Int32)] {
  self.map.iter()
}

///|
pub fn[T] ImmutableMultiset::iter2(
  self : ImmutableMultiset[T],
) -> Iter2[T, Int32] {
  self.map.iter2()
}

///|
pub impl[T : Compare] BitOr for ImmutableMultiset[T] with fn lor(
  self,
  other : ImmutableMultiset[T],
) {
  self.union(other)
}

///|
pub impl[T : Compare] BitAnd for ImmutableMultiset[T] with fn land(
  self,
  other : ImmutableMultiset[T],
) {
  self.intersection(other)
}

///|
pub impl[T : Compare] Sub for ImmutableMultiset[T] with fn sub(
  self,
  other : ImmutableMultiset[T],
) {
  self.difference(other)
}

///|
pub impl[T : Compare] Add for ImmutableMultiset[T] with fn add(
  self,
  other : ImmutableMultiset[T],
) {
  self.sum(other)
}

///|
/// Compares two multisets for equality. O(n) time complexity.
/// 
/// # Example:
/// 
/// ```moonbit
/// test "ImmutableMultiset::eq" {
///   let set1 = ImmutableMultiset::new().add(1, times=2).add(2)
///   let set2 = ImmutableMultiset::new().add(1, times=2).add(2)
///   let set3 = ImmutableMultiset::new().add(1, times=2).add(3)
///   assert_eq!(set1 == set2, true)
///   assert_eq!(set1 == set3, false)
/// }
pub impl[T : Compare] Eq for ImmutableMultiset[T] with fn equal(
  self : ImmutableMultiset[T],
  other : ImmutableMultiset[T],
) {
  if self.size != other.size {
    return false
  }
  for item, count in self.map.iter2() {
    let other_count = other.count(item)
    if count != other_count {
      return false
    }
  }
  true
}

///|
pub impl[T : Show] Show for ImmutableMultiset[T] with fn output(
  self : ImmutableMultiset[T],
  logger : &Logger,
) {
  logger.write_string("@ImmutableMultiset.from_array([")
  let mut first = true
  for item, count in self.iter2() {
    if first {
      first = false
    } else {
      logger.write_string(", ")
    }
    logger.write_string("(")
    logger.write_object(item)
    logger.write_string(", ")
    logger.write_object(count)
    logger.write_string(")")
  }
  logger.write_string("])")
}

///|
/// Converts a FixedArray to an ImmutableMultiset.
///
/// # Example:
/// 
/// ```moonbit nocheck
/// test "ImmutableMultiset::of" {
///   let set = ImmutableMultiset::new().add(1).add(2).add(2)
///   assert_eq(set.count(1), 1)
///   assert_eq(set.count(2), 2)
/// }
/// ```
pub fn[T : Compare] of(arr : FixedArray[T]) -> ImmutableMultiset[T] {
  let mut set = ImmutableMultiset::new()
  for _, item in arr {
    set = set.add(item)
  }
  set
}

///|
/// Converts an Array to an ImmutableMultiset.
pub fn[T : Compare] from_array(arr : Array[T]) -> ImmutableMultiset[T] {
  let mut set = ImmutableMultiset::new()
  for _, item in arr {
    set = set.add(item)
  }
  set
}

///|
/// Converts an iterator to an ImmutableMultiset.
pub fn[T : Compare] from_iter(iter : Iter[T]) -> ImmutableMultiset[T] {
  let mut set = ImmutableMultiset::new()
  for item in iter {
    set = set.add(item)
  }
  set
}

///|
/// Converts an iterator of (element, count) pairs to an ImmutableMultiset.
pub fn[T : Compare] from_iter2(iter : Iter2[T, Int32]) -> ImmutableMultiset[T] {
  let mut set = ImmutableMultiset::new()
  for item, times in iter {
    set = set.add(item, times~)
  }
  set
}
