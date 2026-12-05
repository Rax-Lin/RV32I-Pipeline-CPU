/*
 * Deterministic stress program for the RV32IM pipeline.
 * The workload uses no C library in the bare-metal build.
 * The host build prints reference values for the testbench.
 */
typedef unsigned int u32;
typedef signed int i32;
typedef unsigned short u16;
typedef unsigned char u8;

#define WORD_COUNT 32
#define BYTE_COUNT 48
#define HALF_COUNT 24
#define TRACE_COUNT 16

#ifdef HOST_TEST
#include <stdio.h>
static volatile u32 host_trace[TRACE_COUNT];
#endif

static u32 rotate_left(u32 value, unsigned amount)
{
    return (value << amount) | (value >> (32u - amount));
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

static void fill_words(u32 *words, unsigned count, u32 seed)
{
    unsigned index;
    u32 state = seed;
    for (index = 0; index < count; index++) {
        words[index] = next_random(&state);
    }
}

static u32 sum_words(const u32 *words, unsigned count)
{
    unsigned index;
    u32 sum = 0;
    for (index = 0; index < count; index++) {
        sum += words[index];
    }
    return sum;
}

static u32 xor_words(const u32 *words, unsigned count)
{
    unsigned index;
    u32 value = 0;
    for (index = 0; index < count; index++) {
        value ^= rotate_left(words[index], (index % 31u) + 1u);
    }
    return value;
}

static u32 weighted_sum(const u32 *words, unsigned count)
{
    unsigned index;
    u32 value = 0;
    for (index = 0; index < count; index++) {
        value += words[index] * (index + 3u);
    }
    return value;
}

static void copy_words(u32 *destination, const u32 *source, unsigned count)
{
    unsigned index;
    for (index = 0; index < count; index++) {
        destination[index] = source[index];
    }
}

static void sort_words(u32 *words, unsigned count)
{
    unsigned index;
    for (index = 1; index < count; index++) {
        u32 value = words[index];
        unsigned cursor = index;
        while (cursor > 0 && words[cursor - 1] > value) {
            words[cursor] = words[cursor - 1];
            cursor--;
        }
        words[cursor] = value;
    }
}

static u32 sorted_score(const u32 *words, unsigned count)
{
    unsigned index;
    u32 score = words[0] ^ words[count - 1];
    for (index = 1; index < count; index++) {
        score += (words[index] - words[index - 1]) ^ index;
    }
    return score;
}

static u32 count_above(const u32 *words, unsigned count, u32 limit)
{
    unsigned index;
    u32 hits = 0;
    for (index = 0; index < count; index++) {
        if (words[index] > limit) {
            hits++;
        }
    }
    return hits;
}

static void build_histogram(const u32 *words, unsigned count, u32 *bins)
{
    unsigned index;
    for (index = 0; index < 8; index++) {
        bins[index] = 0;
    }
    for (index = 0; index < count; index++) {
        bins[(words[index] >> 29) & 7u]++;
    }
}

static u32 histogram_score(const u32 *bins)
{
    unsigned index;
    u32 score = 0;
    for (index = 0; index < 8; index++) {
        score += bins[index] * (index + 1u);
    }
    return score;
}

static void fill_bytes(u8 *bytes, unsigned count, u32 seed)
{
    unsigned index;
    u32 state = seed;
    for (index = 0; index < count; index++) {
        bytes[index] = (u8)(next_random(&state) >> 16);
    }
}

static u32 byte_score(const u8 *bytes, unsigned count)
{
    unsigned index;
    u32 score = 0;
    for (index = 0; index < count; index++) {
        i32 signed_byte = (i32)(signed char)bytes[index];
        score += (u32)(signed_byte * (i32)(index + 1u));
    }
    return score;
}

static void fill_halves(u16 *halves, unsigned count, u32 seed)
{
    unsigned index;
    u32 state = seed;
    for (index = 0; index < count; index++) {
        halves[index] = (u16)(next_random(&state) >> 8);
    }
}

static u32 half_score(const u16 *halves, unsigned count)
{
    unsigned index;
    u32 score = 0;
    for (index = 0; index < count; index++) {
        i32 signed_half = (i32)(signed short)halves[index];
        score ^= rotate_left((u32)signed_half, (index % 31u) + 1u);
    }
    return score;
}

static u32 greatest_common_divisor(u32 left, u32 right)
{
    while (right != 0) {
        u32 remainder = left % right;
        left = right;
        right = remainder;
    }
    return left;
}

static u32 division_score(const u32 *words, unsigned count)
{
    unsigned index;
    u32 score = 0;
    for (index = 0; index < count; index++) {
        i32 numerator = (i32)(words[index] & 0x7fffffffu);
        i32 denominator = (i32)((words[(index + 1u) % count] & 255u) + 1u);
        i32 signed_value = (index & 1u) ? -numerator : numerator;
        i32 quotient = signed_value / denominator;
        i32 remainder = signed_value % denominator;
        score += (u32)quotient ^ rotate_left((u32)remainder, 7);
    }
    return score;
}

static u32 multiply_score(const u32 *words, unsigned count)
{
    unsigned index;
    u32 score = 0;
    for (index = 0; index < count; index++) {
        u32 low = words[index] * words[(index + 3u) % count];
        score ^= rotate_left(low, (index % 29u) + 1u);
    }
    return score;
}

static u32 matrix_score(const u32 *words)
{
    u32 a00 = words[0], a01 = words[1];
    u32 a10 = words[2], a11 = words[3];
    u32 b00 = words[4], b01 = words[5];
    u32 b10 = words[6], b11 = words[7];
    u32 c00 = a00 * b00 + a01 * b10;
    u32 c01 = a00 * b01 + a01 * b11;
    u32 c10 = a10 * b00 + a11 * b10;
    u32 c11 = a10 * b01 + a11 * b11;
    return c00 ^ rotate_left(c01, 3) ^
           rotate_left(c10, 9) ^ rotate_left(c11, 17);
}

static u32 fibonacci_score(unsigned count)
{
    unsigned index;
    u32 first = 0;
    u32 second = 1;
    u32 score = 0;
    for (index = 0; index < count; index++) {
        u32 next = first + second;
        score ^= next + index;
        first = second;
        second = next;
    }
    return score;
}

static u32 bit_count(u32 value)
{
    u32 count = 0;
    while (value != 0) {
        value &= value - 1u;
        count++;
    }
    return count;
}

static u32 bit_score(const u32 *words, unsigned count)
{
    unsigned index;
    u32 score = 0;
    for (index = 0; index < count; index++) {
        score += bit_count(words[index]) * (index + 1u);
    }
    return score;
}

static u32 crc32_words(const u32 *words, unsigned count)
{
    unsigned index;
    u32 crc = 0xffffffffu;
    for (index = 0; index < count; index++) {
        u32 value = words[index];
        unsigned bit;
        for (bit = 0; bit < 32; bit++) {
            u32 feedback = (crc ^ value) & 1u;
            crc >>= 1;
            if (feedback) {
                crc ^= 0xedb88320u;
            }
            value >>= 1;
        }
    }
    return ~crc;
}

static u32 run_workload(void)
{
    u32 words[WORD_COUNT];
    u32 sorted[WORD_COUNT];
    u32 bins[8];
    u8 bytes[BYTE_COUNT];
    u16 halves[HALF_COUNT];
    u32 signature = 0x9e3779b9u;
    unsigned index;
#ifdef HOST_TEST
    volatile u32 *trace = host_trace;
#else
    volatile u32 trace_address = 0x400u;
    volatile u32 *trace = (volatile u32 *)trace_address;
#endif
    fill_words(words, WORD_COUNT, 0x13579bdfu);
    copy_words(sorted, words, WORD_COUNT);
    sort_words(sorted, WORD_COUNT);
    fill_bytes(bytes, BYTE_COUNT, 0x2468ace0u);
    fill_halves(halves, HALF_COUNT, 0xdeadbeefu);
    build_histogram(words, WORD_COUNT, bins);

    trace[0] = sum_words(words, WORD_COUNT);
    trace[1] = xor_words(words, WORD_COUNT);
    trace[2] = weighted_sum(words, WORD_COUNT);
    trace[3] = sorted_score(sorted, WORD_COUNT);
    trace[4] = count_above(words, WORD_COUNT, 0x80000000u);
    trace[5] = histogram_score(bins);
    trace[6] = byte_score(bytes, BYTE_COUNT);
    trace[7] = half_score(halves, HALF_COUNT);
    trace[8] = greatest_common_divisor(words[0] | 1u, words[1] | 1u);
    trace[9] = division_score(words, WORD_COUNT);
    trace[10] = multiply_score(words, WORD_COUNT);
    trace[11] = matrix_score(words);
    trace[12] = fibonacci_score(25);
    trace[13] = bit_score(words, WORD_COUNT);
    trace[14] = crc32_words(words, WORD_COUNT);
    trace[15] = sorted[WORD_COUNT / 2u];

    for (index = 0; index < TRACE_COUNT; index++) {
        signature = rotate_left(signature, 5) ^ trace[index];
        signature += (index + 1u) * 0x45d9f3bu;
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
