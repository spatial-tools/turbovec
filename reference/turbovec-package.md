# turbovec: fast compressed vector search with TurboQuant

Stores numeric vectors at 2 to 4 bits per dimension and searches the
compressed form with SIMD kernels.
[`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md)
builds an index from a matrix of vectors, and
[`turbovec_search()`](https://spatial-tools.github.io/turbovec/reference/turbovec_search.md)
finds the nearest vectors of each query.

## See also

[`turbovec_index()`](https://spatial-tools.github.io/turbovec/reference/turbovec_index.md),
[`turbovec_search()`](https://spatial-tools.github.io/turbovec/reference/turbovec_search.md)

## Author

**Maintainer**: Felipe Carlos <felipe@openmsc.org>

Authors:

- Felipe Carlos <felipe@openmsc.org>
