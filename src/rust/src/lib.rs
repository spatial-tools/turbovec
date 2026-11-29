//! R bindings to the `turbovec` crate.
//!
//! The R wrappers in `R/turbovec_*.R` check every argument before calling
//! these functions, so the code here only converts data and reports the
//! errors the crate itself raises.

use extendr_api::prelude::*;
use extendr_api::Result;
use turbovec_core::TurboQuantIndex;

/// Index stored behind the R external pointer of a `turbovec_index`.
pub struct TvIndex {
    inner: TurboQuantIndex,
}

/// Converts an R matrix (column-major f64) to the row-major f32 buffer the
/// crate expects, one vector per row.
fn to_row_major_f32(m: &RMatrix<f64>) -> Vec<f32> {
    let (nrow, ncol) = (m.nrows(), m.ncols());
    let data = m.data();

    let mut out = vec![0f32; nrow * ncol];

    for col in 0..ncol {
        for row in 0..nrow {
            out[row * ncol + col] = data[col * nrow + row] as f32;
        }
    }
    out
}

/// Turns a crate error into an R error with the crate's message.
fn r_error(e: impl std::fmt::Display) -> Error {
    Error::Other(e.to_string())
}

/// Builds an index from an `n x dim` matrix.
/// @noRd
#[extendr]
fn turbovec_index_(x: RMatrix<f64>, bit_width: i32) -> Result<ExternalPtr<TvIndex>> {
    let dim = x.ncols();
    let mut index = TurboQuantIndex::new(dim, bit_width as usize).map_err(r_error)?;

    // the crate rejects an empty buffer, so a matrix without rows gives an
    // empty index
    if x.nrows() > 0 {
        index.add_2d(&to_row_major_f32(&x), dim).map_err(r_error)?;
    }

    // Return!
    Ok(ExternalPtr::new(TvIndex { inner: index }))
}

/// Searches the `k` nearest vectors of each query row.
///
/// Returns `list(scores, indices)`, both `nq x k` matrices. The crate
/// clamps `k` to the index size and returns 0-based row-major results.
/// They are converted to R's 1-based column-major layout here.
/// @noRd
#[extendr]
fn turbovec_search_(index: ExternalPtr<TvIndex>, queries: RMatrix<f64>, k: i32) -> Result<List> {
    let result = index
        .inner
        .try_search(&to_row_major_f32(&queries), k as usize)
        .map_err(r_error)?;

    let (nq, k) = (result.nq, result.k);
    let scores = RMatrix::new_matrix(nq, k, |r, c| result.scores[r * k + c] as f64);
    let indices = RMatrix::new_matrix(nq, k, |r, c| (result.indices[r * k + c] + 1) as i32);

    Ok(list!(scores = scores, indices = indices))
}

/// Reports the size of an index: `list(n, dim, bit_width)`.
///
/// `n` is a double because the number of vectors can exceed R's integer range.
/// @noRd
#[extendr]
fn turbovec_info_(index: ExternalPtr<TvIndex>) -> List {
    let index = &index.inner;

    list!(
        n = index.len() as f64,
        dim = index.dim_opt().unwrap_or(0) as i32,
        bit_width = index.bit_width() as i32
    )
}

extendr_module! {
    mod turbovec;
    fn turbovec_index_;
    fn turbovec_search_;
    fn turbovec_info_;
}
