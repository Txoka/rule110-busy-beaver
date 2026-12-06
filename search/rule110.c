/*
 * Rule 110 with a finite center, bi-infinite periodic tails, and first-hit semantics.
 * Build: cc -std=c17 -O3 -Wall -Wextra -Wpedantic search/rule110.c -o rule110
 */
#include <errno.h>
#include <inttypes.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

static const char halt_word[] = "01101001101000";
enum { WORD_BITS = 64, HALT_BITS = sizeof(halt_word) - 1, CENSUS_MAX = 20 };

struct words { uint64_t *v; size_t cap; };
struct bytes { unsigned char *v; size_t cap; };
struct runner {
    struct words row[2];
    struct bytes left[2], right[2];
};
struct result {
    int halted;
    size_t steps;
    int64_t position;
};

static size_t words_for(size_t bits)
{
    return bits / WORD_BITS + (bits % WORD_BITS != 0);
}

static int reserve_words(struct words *b, size_t need)
{
    if (need <= b->cap) return 1;
    const size_t max = SIZE_MAX / sizeof(*b->v);
    if (need > max) return 0;
    size_t cap = b->cap > max / 2 ? max : b->cap * 2;
    if (cap < need) cap = need;
    uint64_t *v = realloc(b->v, cap * sizeof(*v));
    if (!v) return 0;
    b->v = v;
    b->cap = cap;
    return 1;
}

static int reserve_bytes(struct bytes *b, size_t need)
{
    if (need <= b->cap) return 1;
    unsigned char *v = realloc(b->v, need);
    if (!v) return 0;
    b->v = v;
    b->cap = need;
    return 1;
}

static void runner_free(struct runner *x)
{
    for (size_t j = 0; j < 2; ++j) {
        free(x->row[j].v);
        free(x->left[j].v);
        free(x->right[j].v);
    }
}

static uint64_t low_mask(size_t bits)
{
    return bits == WORD_BITS ? UINT64_MAX : (UINT64_C(1) << bits) - 1;
}

static void add_bit(uint64_t *row, size_t i, unsigned bit)
{
    row[i / WORD_BITS] |= (uint64_t)bit << (i % WORD_BITS);
}

/* Find the first (leftmost) matching start in the retained row. */
static int find_hit(const uint64_t *row, size_t width, size_t *hit)
{
    const size_t starts = width - HALT_BITS + 1;
    for (size_t w = 0; w < words_for(starts); ++w) {
        uint64_t match = UINT64_MAX;
        /* 64 potential starting positions in parallel, including word seams. */
        for (size_t q = 0; q < HALT_BITS && match; ++q) {
            uint64_t match_bit = row[w] >> q;
            if (q) match_bit |= row[w+1] << (WORD_BITS-q);
            match &= halt_word[q] == '1' ? match_bit : ~match_bit;
        }
        const size_t available = starts - w * WORD_BITS;
        if (available < WORD_BITS) match &= low_mask(available);
        if (match) {
#if defined(__GNUC__) || defined(__clang__)
            const unsigned j = (unsigned)__builtin_ctzll(match);
#else
            unsigned j = 0;
            while (!(match & UINT64_C(1))) { match >>= 1; ++j; }
#endif
            *hit = w * WORD_BITS + j;
            return 1;
        }
    }
    return 0;
}

static size_t mod_signed(int64_t i, size_t period)
{
    const int64_t d = (int64_t)period;
    const int64_t rem = i % d;
    return (size_t)(rem < 0 ? rem + d : rem);
}

static size_t increment_mod(size_t i, size_t period)
{
    return i + 1 == period ? 0 : i + 1;
}

static void step_period(const unsigned char *src, unsigned char *dst, size_t n)
{
    unsigned a = src[n-1], b = src[0];
    for (size_t i = 0; i < n; ++i) {
        const unsigned c = src[increment_mod(i,n)];
        dst[i] = (unsigned char)((b | c) & ~(a & b & c));
        a = b;
        b = c;
    }
}

/*
 * At time t, the left and right regions strictly outside [-t, |C|+t)
 * agree with independent ring evolutions of the original tail periods.
 * Retain [-t-padL, |C|+t+padR) with pad = period + |halt word|-1.
 * This includes a full period of possible start positions in either
 * tail and every start whose window meets the center/dependency cone.
 */
static int simulate(struct runner *x, const char *l, const char *c, const char *r,
                    size_t limit, struct result *answer)
{
    const size_t nl = strlen(l), nc = strlen(c), nr = strlen(r);
    const size_t max = (SIZE_MAX < INT64_MAX ? SIZE_MAX : (size_t)INT64_MAX) - WORD_BITS;
    if (nl > max - (HALT_BITS-1) || nr > max - (HALT_BITS-1)) return 0;
    const size_t padL = nl + HALT_BITS-1, padR = nr + HALT_BITS-1;
    if (padL > max - padR || nc > max - padL - padR) return 0;
    size_t width = padL + nc + padR;
    if (limit > (max - width) / 2) return 0;
    if (!reserve_words(&x->row[0], words_for(width)+1)) return 0;
    for (size_t j = 0; j < 2; ++j) {
        if (!reserve_bytes(&x->left[j], nl) || !reserve_bytes(&x->right[j], nr)) return 0;
    }

    memset(x->row[0].v, 0, (words_for(width)+1) * sizeof(uint64_t));
    for (size_t i = 0; i < nl; ++i) x->left[0].v[i] = (unsigned char)(l[i]-'0');
    for (size_t i = 0; i < nr; ++i) x->right[0].v[i] = (unsigned char)(r[i]-'0');
    int64_t origin = -(int64_t)padL;
    size_t li = mod_signed(origin, nl);
    for (size_t i = 0; i < padL; ++i) {
        add_bit(x->row[0].v, i, x->left[0].v[li]);
        li = increment_mod(li,nl);
    }
    for (size_t i = 0; i < nc; ++i) add_bit(x->row[0].v, padL+i, (unsigned)(c[i]-'0'));
    size_t ri = 0;
    for (size_t i = 0; i < padR; ++i) {
        add_bit(x->row[0].v, padL+nc+i, x->right[0].v[ri]);
        ri = increment_mod(ri,nr);
    }

    for (size_t t = 0; ; ++t) {
        const size_t cur = t & 1, out = cur ^ 1;
        size_t hit;
        if (find_hit(x->row[cur].v, width, &hit)) {
            *answer = (struct result){1, t, origin+(int64_t)hit};
            return 1;
        }
        if (t == limit) {
            *answer = (struct result){0, t, 0};
            return 1;
        }

        const size_t next_width = width+2;
        const size_t span = words_for(next_width);
        if (!reserve_words(&x->row[out], span+1)) return 0;
        uint64_t *src = x->row[cur].v;
        uint64_t *dst = x->row[out].v;
        const unsigned char *left = x->left[cur].v, *right = x->right[cur].v;

        /* Two ghost cells per side make the new row expand by one each way. */
        ri = (padR + t) % nr;
        add_bit(src, width, right[ri]);
        add_bit(src, width+1, right[increment_mod(ri,nr)]);
        li = mod_signed(origin-2, nl);
        uint64_t prev = ((uint64_t)left[li] << (WORD_BITS-2)) |
            ((uint64_t)left[increment_mod(li,nl)] << (WORD_BITS-1));
        for (size_t w = 0; w < span; ++w) {
            const uint64_t z = src[w];
            const uint64_t b = (z << 1) | (prev >> (WORD_BITS-1));
            const uint64_t a = (z << 2) | (prev >> (WORD_BITS-2));
            dst[w] = (b | z) & ~(a & b & z);
            prev = z;
        }
        if (next_width % WORD_BITS) dst[span-1] &= low_mask(next_width % WORD_BITS);
        dst[span] = 0;
        step_period(left, x->left[out].v, nl);
        step_period(right, x->right[out].v, nr);
        width = next_width;
        --origin;
    }
}

static int parse_size(const char *arg, size_t *out)
{
    if (!*arg || strspn(arg, "0123456789") != strlen(arg)) return 0;
    char *end;
    errno = 0;
    const uintmax_t value = strtoumax(arg, &end, 10);
    if (errno || *end || value > SIZE_MAX) return 0;
    *out = (size_t)value;
    return 1;
}

static int binary(const char *str)
{
    return strspn(str,"01") == strlen(str);
}

static void print_machine(const char *l, const char *c, const char *r)
{
    printf("[\"%s\",\"%s\",\"%s\"]", l,c,r);
}

static void print_result(const char *l, const char *c, const char *r, struct result a)
{
    fputs("{\"machine\":", stdout);
    print_machine(l,c,r);
    if (a.halted)
        printf(",\"status\":\"halt\",\"steps\":%zu,\"position\":%" PRId64 "}\n", a.steps,a.position);
    else
        printf(",\"status\":\"cutoff\",\"steps\":%zu,\"position\":null}\n", a.steps);
}

static int census(struct runner *x, size_t n, size_t limit, int rows)
{
    char w[CENSUS_MAX+1], l[CENSUS_MAX+1], c[CENSUS_MAX+1], r[CENSUS_MAX+1];
    char ml[CENSUS_MAX+1], mc[CENSUS_MAX+1], mr[CENSUS_MAX+1];
    size_t max_halt = 0;
    uint64_t halts = 0, cutoffs = 0;
    w[n] = '\0';
    for (uint64_t word = 0; n >= 2 && word < (UINT64_C(1) << n); ++word) {
        for (size_t i = 0; i < n; ++i) w[i] = (char)('0'+((word>>(n-i-1)) & 1));
        for (size_t a = 1; a < n; ++a) {
            memcpy(l,w,a);
            l[a] = '\0';
            for (size_t b = a; b < n; ++b) {
                memcpy(c,w+a,b-a);
                c[b-a] = '\0';
                memcpy(r,w+b,n-b+1);
                struct result out;
                if (!simulate(x,l,c,r,limit,&out)) return 0;
                if (rows) print_result(l,c,r,out);
                if (out.halted) {
                    if (!halts || out.steps > max_halt) {
                        max_halt = out.steps;
                        strcpy(ml,l);
                        strcpy(mc,c);
                        strcpy(mr,r);
                    }
                    ++halts;
                } else ++cutoffs;
            }
        }
    }
    if (!rows) {
        printf("{\"size\":%zu,\"limit\":%zu,\"descriptions\":%" PRIu64
               ",\"halting\":%" PRIu64 ",\"cutoff\":%" PRIu64 ",\"max_halt\":",
               n,limit,halts+cutoffs,halts,cutoffs);
        if (halts) {
            printf("%zu,\"witness\":",max_halt);
            print_machine(ml,mc,mr);
        } else fputs("null,\"witness\":null",stdout);
        puts("}");
    }
    return 1;
}

static int usage(const char *name)
{
    fprintf(stderr,
        "Usage: %s run L C R LIMIT\n"
        "       %s census SIZE LIMIT [--rows]\n"
        "L and R must be nonempty binary strings; pass '' for an empty center.\n"
        "A cutoff means no halt was detected through LIMIT, not nonhalting.\n",name,name);
    return 2;
}

int main(int argc, char **argv)
{
    struct runner x = {0};
    size_t n, limit;
    int ok;
    if (argc == 6 && strcmp(argv[1],"run") == 0) {
        const char *l=argv[2], *c=argv[3], *r=argv[4];
        if (!*l || !*r || !binary(l) || !binary(c) || !binary(r) ||
            !parse_size(argv[5],&limit)) return usage(argv[0]);
        struct result out;
        ok = simulate(&x,l,c,r,limit,&out);
        if (ok) print_result(l,c,r,out);
    } else if ((argc == 4 || (argc == 5 && strcmp(argv[4],"--rows") == 0)) &&
               argc > 1 && strcmp(argv[1],"census") == 0) {
        if (!parse_size(argv[2],&n) || n > CENSUS_MAX || !parse_size(argv[3],&limit))
            return usage(argv[0]);
        ok = census(&x,n,limit,argc == 5);
    } else return usage(argv[0]);

    runner_free(&x);
    if (!ok) {
        fputs("Tape range too large or unable to allocate finite simulation buffers.\n",stderr);
        return 2;
    }
    return fflush(stdout) == EOF || ferror(stdout) ? 2 : 0;
}
