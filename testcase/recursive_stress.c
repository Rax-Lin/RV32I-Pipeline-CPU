/*
 * Larger bare-metal RV32IM workload.
 * Recursion, branches, loads, stores, multiplication, and division are used.
 * HOST_TEST prints values for an independent CPU simulation comparison.
 */
typedef unsigned int u32;
typedef signed int i32;

#define ITEM_COUNT 192
#define TREE_COUNT 127
#define MEMO_COUNT 32
#define TRACE_COUNT 16

#ifdef HOST_TEST
#include <stdio.h>
static volatile u32 host_trace[TRACE_COUNT];
#endif

static u32 rotate_left(u32 value, unsigned shift)
{
    return (value << shift) | (value >> (32u - shift));
}

static u32 next_random(u32 *state)
{
    u32 value = *state;
    value ^= value << 13;
    value ^= value >> 17;
    value ^= value << 5;
    *state = value;
    return value;
}

static void merge_ranges(u32 *items, u32 *scratch,
                         unsigned left, unsigned middle, unsigned right)
{
    unsigned first = left;
    unsigned second = middle;
    unsigned output = left;

    while (first < middle && second < right) {
        if (items[first] <= items[second]) {
            scratch[output++] = items[first++];
        } else {
            scratch[output++] = items[second++];
        }
    }
    while (first < middle) {
        scratch[output++] = items[first++];
    }
    while (second < right) {
        scratch[output++] = items[second++];
    }
    for (output = left; output < right; output++) {
        items[output] = scratch[output];
    }
}

__attribute__((noinline))
static void merge_sort_recursive(u32 *items, u32 *scratch,
                                 unsigned left, unsigned right,
                                 unsigned depth, unsigned *deepest)
{
    unsigned middle;
    if (depth > *deepest) {
        *deepest = depth;
    }
    if (right - left <= 1u) {
        return;
    }
    middle = left + (right - left) / 2u;
    merge_sort_recursive(items, scratch, left, middle, depth + 1u, deepest);
    merge_sort_recursive(items, scratch, middle, right, depth + 1u, deepest);
    merge_ranges(items, scratch, left, middle, right);
}

__attribute__((noinline))
static i32 binary_search_recursive(const u32 *items, u32 target,
                                   i32 left, i32 right)
{
    i32 middle;
    if (left >= right) {
        return -1;
    }
    middle = left + (right - left) / 2;
    if (items[middle] == target) {
        return middle;
    }
    if (target < items[middle]) {
        return binary_search_recursive(items, target, left, middle);
    }
    return binary_search_recursive(items, target, middle + 1, right);
}

__attribute__((noinline))
static u32 walk_tree_recursive(const u32 *tree,
                               unsigned index, unsigned depth)
{
    u32 left;
    u32 right;
    if (index >= TREE_COUNT) {
        return 0x6a09e667u ^ depth;
    }
    left = walk_tree_recursive(tree, index * 2u + 1u, depth + 1u);
    right = walk_tree_recursive(tree, index * 2u + 2u, depth + 1u);
    return rotate_left(tree[index] ^ left, 5) +
           rotate_left(right, 11) + depth;
}

__attribute__((noinline))
static u32 fibonacci_recursive(unsigned index, u32 *memo)
{
    u32 value;
    if (index < 2u) {
        return index;
    }
    if (memo[index] != 0xffffffffu) {
        return memo[index];
    }
    value = fibonacci_recursive(index - 1u, memo);
    value += fibonacci_recursive(index - 2u, memo);
    memo[index] = value;
    return value;
}

__attribute__((noinline))
static u32 gcd_recursive(u32 left, u32 right)
{
    if (right == 0u) {
        return left;
    }
    return gcd_recursive(right, left % right);
}

static u32 sum_items(const u32 *items, unsigned count)
{
    unsigned index;
    u32 sum = 0;
    for (index = 0; index < count; index++) {
        sum += items[index];
    }
    return sum;
}

static u32 order_checksum(const u32 *items, unsigned count)
{
    unsigned index;
    u32 value = 0x31415926u;
    for (index = 0; index < count; index++) {
        value = rotate_left(value, 7) ^ items[index];
        value += (index + 1u) * 17u;
    }
    return value;
}

static u32 count_inversions(const u32 *items, unsigned count)
{
    unsigned first;
    unsigned second;
    u32 inversions = 0;
    for (first = 0; first < count; first++) {
        for (second = first + 1u; second < count; second++) {
            if (items[first] > items[second]) {
                inversions++;
            }
        }
    }
    return inversions;
}

static u32 branch_storm(u32 seed, unsigned rounds)
{
    unsigned index;
    u32 state = seed;
    u32 score = 0;
    for (index = 0; index < rounds; index++) {
        u32 value = next_random(&state);
        if (value & 1u) {
            score += value ^ index;
        } else if (value & 2u) {
            score ^= rotate_left(value, 3);
        } else if (value & 4u) {
            score -= value | index;
        } else {
            score = rotate_left(score, 9) + value;
        }
        if ((value & 255u) < 73u) {
            score ^= 0xa5a5a5a5u;
        }
        if ((index & 31u) == 0u) {
            score += state >> 13;
        }
    }
    return score;
}

static u32 division_mix(const u32 *items, unsigned count)
{
    unsigned index;
    u32 result = 0;
    for (index = 0; index < count; index++) {
        u32 numerator = items[index];
        u32 denominator = (items[(index + 7u) % count] & 1023u) + 1u;
        i32 signed_numerator = (i32)(numerator & 0x3fffffffu);
        i32 signed_denominator = (i32)(denominator | 1u);
        u32 quotient = numerator / denominator;
        u32 remainder = numerator % denominator;
        i32 signed_result = signed_numerator / signed_denominator;
        if (index & 1u) {
            signed_result = -signed_result;
        }
        result ^= rotate_left(quotient + remainder, 3);
        result += (u32)signed_result * (index + 1u);
    }
    return result;
}

static u32 run_workload(void)
{
    u32 original[ITEM_COUNT];
    u32 sorted[ITEM_COUNT];
    u32 scratch[ITEM_COUNT];
    u32 tree[TREE_COUNT];
    u32 memo[MEMO_COUNT];
    u32 random_state = 0x72ab19cdu;
    u32 signature = 0x243f6a88u;
    unsigned index;
    unsigned deepest = 0;
#ifdef HOST_TEST
    volatile u32 *trace = host_trace;
#else
    volatile u32 trace_address = 0x600u;
    volatile u32 *trace = (volatile u32 *)trace_address;
#endif
    for (index = 0; index < ITEM_COUNT; index++) {
        original[index] = next_random(&random_state);
        sorted[index] = original[index];
    }
    for (index = 0; index < TREE_COUNT; index++) {
        tree[index] = next_random(&random_state);
    }
    for (index = 0; index < MEMO_COUNT; index++) {
        memo[index] = 0xffffffffu;
    }

    trace[0] = sum_items(original, ITEM_COUNT);
    trace[1] = count_inversions(original, ITEM_COUNT);
    merge_sort_recursive(sorted, scratch, 0, ITEM_COUNT, 1, &deepest);
    trace[2] = sum_items(sorted, ITEM_COUNT);
    trace[3] = order_checksum(sorted, ITEM_COUNT);
    trace[4] = (u32)binary_search_recursive(
        sorted, sorted[ITEM_COUNT / 2u], 0, ITEM_COUNT);
    trace[5] = (u32)binary_search_recursive(
        sorted, 0xffffffffu, 0, ITEM_COUNT);
    trace[6] = deepest;
    trace[7] = walk_tree_recursive(tree, 0, 0);
    trace[8] = fibonacci_recursive(30, memo);
    trace[9] = gcd_recursive(original[0] | 1u, original[1] | 1u);
    trace[10] = branch_storm(original[2], 4096);
    trace[11] = division_mix(original, 96);
    trace[12] = original[0] * original[ITEM_COUNT - 1u];
    trace[13] = sorted[0];
    trace[14] = sorted[ITEM_COUNT - 1u];
    trace[15] = sorted[ITEM_COUNT / 2u];

    for (index = 0; index < TRACE_COUNT; index++) {
        signature = rotate_left(signature ^ trace[index], 5);
        signature += (index + 1u) * 0x9e3779b9u;
    }
    return signature;
}

#ifdef HOST_TEST
int main(void)
{
    unsigned index;
    u32 result = run_workload();
    printf("%08x\n", result);
    for (index = 0; index < TRACE_COUNT; index++) {
        printf("%08x\n", host_trace[index]);
    }
    return 0;
}
#else
int main(void)
{
    return (int)run_workload();
}
#endif
