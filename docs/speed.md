# Speed and memory

Measured on 24 December 2026, with Pharo 14 on an Apple silicon laptop. In an image
with the group `Tests`, this measures again:

```smalltalk
SpoofBenchmark new times.
SpoofBenchmark new memory.
```

## Speed

| What | Time |
|---|--:|
| Read the tables, once in the life of an image | 24 ms |
| Find the groups that look alike among 100,000 names | 0.6 s |
| Check 100,000 names: characters, scripts, digits, marks | 2.5 s |
| Check all code of the image, about 160,000 sources | 21 s |

The names are selectors of the image. In half of them some letters are replaced by
Greek and Cyrillic ones. Names with Hebrew letters take longer, because their order
on the screen must be found: 1.6 s for 100,000 names with one such letter each.

The names are grouped by their skeletons in a dictionary, so twice as many names
take twice as long, and not four times.

`SpoofLookAlikes` is slower, some milliseconds for each name. It follows all the
characters of Unicode that could write a part of the name.

## Memory

| What | Bytes |
|---|--:|
| The tables, packed in the code | 53,040 |
| The tables, once they are read | 403,296 |
| The same, once `SpoofLookAlikes` was used | 934,336 |

An image that has the library and does not use it has only the first.

## Normalization

UTS #39 needs the normalization forms C and D of Unicode. No image of Pharo 13 to 15
has them. Three libraries do, and each was tried with the `NormalizationTest.txt` of
Unicode 18.0.0, which has 20,171 lines:

| Library | Forms | Lines that fail | Memory |
|---|---|--:|--:|
| [pharo-unicode](https://github.com/pharo-contributions/pharo-unicode), commit `90efb84` | C and D | 1 | 6,000,328 bytes |
| pharo-whatwg-url, commit `b22b59e` | C | 0 | 613,600 bytes |
| [pharo-collation](https://github.com/Gabriel-Darbord/pharo-collation), commit `453bd8a` | D | 0 | 206,152 bytes |
| `SpoofNormalizer`, in this library | C and D | 0 | 67,608 bytes |

pharo-unicode also reads the files of Unicode from the network, at their latest
version, when it is first used. So this library has its own normalizer: it needs
only the decompositions and the compositions, and has the rest of the data already.

pharo-bidi is the one dependency. It has the bidirectional algorithm and the
search for marks that reorder a line, which would be much more to write again.
pharo-unicode-segmentation is not needed: it has no property for the script of a
character.
