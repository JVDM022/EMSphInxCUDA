#ifndef _EBSD_HEXGRID_H_
#define _EBSD_HEXGRID_H_

#include <algorithm>
#include <cstring>
#include <memory>
#include <mutex>
#include <stdexcept>
#include <vector>

#include "modality/ebsd/pattern.hpp"

namespace emsphinx {

	namespace ebsd {

		//@brief: present the patterns of a hexagonal-grid scan as a square grid
		//@note : TSL/EDAX hex scans alternate between rows of nOdd and nEven points (row 0 has nOdd).
		//        The square grid keeps the first min(nOdd, nEven) points of every row and drops the
		//        extra one at the end of each long row: the usual nearest-neighbour hex -> square
		//        conversion, with the scan step along y equal to the hex row spacing.
		class HexGridPatternFile : public PatternFile {
			std::shared_ptr<PatternFile> src ;//patterns in hex order
			size_t                       nOdd;//points in even rows (0, 2, 4, ...)
			size_t                       nEvn;//points in odd  rows (1, 3, 5, ...)
			size_t                       nRow;//number of rows
			size_t                       sqW ;//width of the square grid

			public:
				//@brief     : wrap a pattern file
				//@param pat : patterns in hex grid order
				//@param odd : NCOLS_ODD  (points in rows 0, 2, 4, ...)
				//@param even: NCOLS_EVEN (points in rows 1, 3, 5, ...)
				//@param rows: NROWS
				HexGridPatternFile(std::shared_ptr<PatternFile> pat, const size_t odd, const size_t even, const size_t rows) :
					src(pat), nOdd(odd), nEvn(even), nRow(rows), sqW(std::min(odd, even)) {
					if(0 == odd || 0 == even || 0 == rows) throw std::runtime_error("hex grid needs NCOLS_ODD, NCOLS_EVEN and NROWS > 0");
					setShape(src->width(), src->height(), src->pixelType());
					flp = src->flipY();
					setNum(sqW * nRow);
				}

				//@brief : number of hex grid points the patterns must cover
				size_t hexPoints() const {return (nRow / 2) * (nOdd + nEvn) + (nRow % 2) * nOdd;}

				//@brief    : square grid index of a pattern in hex order
				//@param fi : index of the pattern in the file
				//@return   : index in the square grid, or -1 if the pattern is dropped
				int64_t squareIndex(const size_t fi) const {
					const size_t pair = fi / (nOdd + nEvn);
					const size_t rem  = fi % (nOdd + nEvn);
					const size_t row  = 2 * pair + (rem < nOdd ? 0 : 1);
					const size_t col  = rem < nOdd ? rem : rem - nOdd;
					if(row >= nRow || col >= sqW) return -1;
					return (int64_t)(row * sqW + col);
				}

				//@brief    : extract the next batch of patterns (square grid indices)
				//@param out: location to write
				//@param cnt: maximum number of patterns to extract
				//@return   : square grid indices of the patterns extracted (empty when there are none left)
				//@note     : returns full batches like the other pattern files (callers count batches)
				std::vector<size_t> extract(char * const out, const size_t cnt) const {
					std::lock_guard<std::mutex> lock(mut);//consecutive source batches for one output batch
					const size_t bytes = imBytes();
					std::vector<size_t> kept;
					while(kept.size() < cnt) {
						char * const dst = out + kept.size() * bytes;
						const std::vector<size_t> idx = src->extract(dst, cnt - kept.size());
						if(idx.empty()) break;//no patterns left
						const size_t start = kept.size();
						for(size_t i = 0; i < idx.size(); i++) {
							const int64_t sq = squareIndex(idx[i]);
							if(sq < 0) continue;//extra point at the end of a long row
							const size_t slot = kept.size() - start;
							if(slot != i) std::memmove(dst + slot * bytes, dst + i * bytes, bytes);
							kept.push_back((size_t)sq);
						}
					}
					return kept;
				}
		};

		//@brief     : open the patterns of a scan, as a square grid
		//@param name: pattern file
		//@param aux : dataset name (hdf5)
		//@param px  : pattern width
		//@param py  : pattern height
		//@param hex : {NCOLS_ODD, NCOLS_EVEN, NROWS} for a hexagonal grid scan, zeros for a square grid
		//@return    : the patterns
		inline std::shared_ptr<PatternFile> OpenScanPatterns(const std::string& name, const std::string& aux, const size_t px, const size_t py, const int hex[3]) {
			std::shared_ptr<PatternFile> pat = PatternFile::Read(name, aux, px, py);
			if(hex[0] <= 0) return pat;
			std::shared_ptr<HexGridPatternFile> h = std::make_shared<HexGridPatternFile>(pat, hex[0], hex[1], hex[2]);
			if(pat->numPat() < h->hexPoints()) throw std::runtime_error("the pattern file has " + std::to_string(pat->numPat()) + " patterns but the hex grid scan has " + std::to_string(h->hexPoints()) + " points");
			return h;
		}

	}//ebsd

}//emsphinx

#endif//_EBSD_HEXGRID_H_
