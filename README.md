© 2026 Kirk Rader

# fifo

A [Racket] package that implements a simple FIFO queue using a mutable list
wrapped in a two-element vector.

[While marginally useful, the primary purpose of this package is as a platform
for learning Racket's packaging and documentation features.]

## Usage

For a production install:

```
raco pkg install fifo
```

Then create and run the following in _DrRacket_ or _VS Code_:

```scheme
#lang racket/base

(require fifo)

(let ((fifo (make-fifo 0 1 2)))
    (fifo-push! fifo 'a)
    (let loop ((done (fifo-empty? fifo)))
        (unless done
            (displayln (fifo-pop! fifo))
            (loop (fifo-empty? fifo)))))
```

which sends the following to `stdout`:

```
0
1
2
a
```

## Development

1. [Install Racket](https://download.racket-lang.org/)

2. Install build-time dependency:
   ```bash
   raco pkg install scribble-math
   ```

3. Clone this repository:
   ```bash
   git clone https://github.com/parasaurolophus/fifo.git
   ```

4. Change to `fifo` direcctory:
   ```bash
   cd fifo
   ```

5. Run unit tests:
   ```bash
   raco test main.rkt
   ```

6. Install package:
   ```bash
   raco install
   ```

7. View docs:
   ```bash
   raco docs fifo
   ```

8. Update package after making local changes:
   ```bash
   raco setup fifo
   ```

## Theory of Operation

This implementation represents a FIFO queue as a two-element vector. The first
element refers to the head of the queue and the second element refers to the
tail. The queue itself is represented by a mutable list (i.e. a list-like
structure made using `mcons` instead of `cons` because of Racket's departure
from Lisp, let alone Scheme. [Sigh. Kids these days!]) Both elements are the
empty list when the queue is empty, e.g. as a result of calling `(make-fifo)`
with no arguments.

I.e. when `(fifo-empty? fifo)` returns `#t`, `(vector-ref fifo 0)` and
`(vector-ref fifo 1)` both return `'()`.

When `(fifo-emtpy? fifo)` returns `#f`, `(vetor-ref fifo 0)` refers to the first
`mcons` cell in a mutable list while `(vector-ref fifo 1)` refers to the last
`mcons` cell in the same mutable list.

When `(fifo-length fifo)` returns 1, the first and second elements of the vector
refer to the same `mcons` cell, because the list only contains that one mutable
pair.

As elements are added to the queue, `fifo-push!` creates new `mcons` cells and
extends the list using `(set-mcdr! tail entry)` and then upading `tail` to
`(mcdr tail)`, where `tail` refers to `(vector-ref fifo 1)`. I.e. as the list is
extended at its end, the number of cells between the head and the tail
references increases.

As element are removed from the queue, `fifo-pop!` returns the result of
`(mcar head)` and updates `head` to `(mcdr head)` where `head` refers to
`(vector-ref fifo 0)`. When `mcdr` returns `'()`, `fifo-pop!` also updates the
tail of the queue to refer to `'()`. I.e. as the list is shortened from its
head, the number of cells between the head and tail decreases until they
eventully refer to the same `mcons` cell and then the empty list.

In pseudo-code:

| Operation                   | Outcome                                                                                                                     |
|-----------------------------|-----------------------------------------------------------------------------------------------------------------------------|
| `(define fifo (make‑fifo))` | `fifo` is `['(), '()']`                                                                                                     |
| `(fifo‑push! fifo 'a)`      | `fifo` is `[entry1, entry1]` where `entry1` is `(mcons 'a '())`                                                             |
| `(fifo‑push! fifo 'b)`      | `fifo` is `[entry1, entry2]` where `entry2` is `(mcons 'b '())` and `entry1`'s `mcdr` has been updated to refer to `entry2` |
| `(fifo-push! fifo 'c)`      | `fifo` is `[entry1, entry3]` where `entry3` is `(mcons 'c '())` and `entry2`'s `mcdr` has been updated to refer to `entry3` |
| `(fifo‑pop! fifo)`          | return `'a` and `fifo` is `[entry2, entry3]`                                                                                |
| `(fifo‑pop! fifo)`          | return `'a` and `fifo` is `[entry3, entry3]`                                                                                |
| `(fifo‑pop! fifo)`          | return `'c` and `fifo` is `['(), '()]`                                                                                      |
| `(fifo‑pop! fifo)`          | return `#<void>` and `fifo` is unchanged                                                                                    |

Note that, as shown by the last entry in the preceding table, `(fifo-pop! fifo)`
returns `#<void>` when `(fifo-empty? fifo)` returns `#t` rather than signaling
an error. This is by design.

<details>

<summary>Rationale</summary>

An empty queue isn't broken, it's just empty. Why should its failure to produce
a next element be treated as an error? Does it not make more sense just to
return nothing? More practically, you'd have to perform sanity checks either way
so checking the return value from `fifo-pop!` isn't actually any more onerous
than checking `fifo-empty?` before calling it. And you'll probably end up
checking the result in any case, so why perform two sanity checks when one will
do, so long as `fifo-pop!` refrains from forcing you to do the one beforehand,
as well?

[Rule of thumb for design / code reviews: return result checking is almost
always necessary, so exception based error signaling usually just adds design
complication and runtime overhead setting up and tearing down stack-winding
protections to no very good purpose. I am not unique in this understanding.

For example, the IEEE-754 specification from time immermorial has included
features many people find to be counter-intuitive, such as treating positive and
negative 0 as distinct "real" numbers, including positive and negative ∞ as
"real" numbers, and including a "numeric" representation for "Not a Number"
(NaN) in its data types precisely so as to eliminate the need for floating-point
operations ever to raise exceptions while preserving the maximum degree of
consistency for the outcome of mathematical calculations, even for cases like
division by zero. This is not entirely irrational (pun intended). After all,
given that:

$\lim\limits_{x \to \infty} \left( \frac 1 x \right) = 0$

then its algebraic inverse must also be true:

$\lim\limits_{x \to 0} \left( \frac 1 x \right) = \infty $

and, assuming the standard rules of sign agreement, $\frac r {+\infty}$ should
be -0 and $\frac r {+0}$ should be -∞ where $r$ is negative. Such reasoning does
not rescue floating-point numbers from all possible "you just can't do that"
scenarios, however. For example, according to the rule that dividing any number
by itself should be 1, you might infer that $\frac 0 0$ should be 1. But
according to the preceding formulas, $\frac r 0$ should be ±∞ for any $r \in
\mathbb{R}$. Because $0 \in \mathbb{R}$ and ${|1|} ≠ {|∞|}$, $\frac {\pm 0} {\pm
0}$ must be `NaN`.]

If none of that convinces you such that you still prefer that an error be
signaled, you could fork this repository and alter the implementation of
`fifo-pop!` to use `cond` instead of `when` and raise an error in the `else`
clause. Just don't expect me to approve any resulting merge requests! [And, yes,
you kids stay off my lawn! 🙂]

</summary>

[Racket]: https://racket-lang.org/
