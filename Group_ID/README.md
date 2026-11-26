# Group_ID - Eclat bằng Julia

Đồ án khai thác tập phổ biến (Frequent Itemset Mining, FIM), cài đặt Eclat từ mô tả trong bài báo gốc của Zaki (2000). Đây là khung dự án ban đầu; thuật toán, thực nghiệm và báo cáo chưa được triển khai.

## Phạm vi đã chốt

- Thuật toán: Eclat, tự cài đặt từ bài báo; không sao chép mã SPMF hay cài đặt FIM có sẵn.
- Baseline: tid-list dạng vector TID đã sắp xếp, phân hoạch theo prefix (prefix equivalence classes), tìm kiếm bottom-up.
- Tối ưu cần đánh giá: BitVector so với vector TID trên cùng input và cùng cấu hình.
- Đối chiếu: SPMF chỉ là implementation tham chiếu để so đúng/sai và hiệu năng.
- Benchmark: FIMI Retail cùng Chess, Accidents và T10I4D100K.
- Ứng dụng 1: phân tích giỏ hàng trên UCI Online Retail để có tên sản phẩm; FIMI Retail giữ vai trò benchmark (bộ này không có item names).
- Ứng dụng 2: chưa chốt cho tới khi xác định được nguồn dữ liệu và cách mã hóa có ý nghĩa. Phải chọn một trong các hướng của đề (sinh học hoặc mẫu trực quan trên ảnh), hoặc xin giảng viên đồng ý cho phương án khác.

## Quy ước dữ liệu và support

- `minsup` là **số giao dịch tối thiểu**, không phải tỷ lệ; CLI nhận số nguyên dương.
- Một itemset là phổ biến khi `support >= minsup`.
- Mỗi dòng không rỗng là một giao dịch; dòng trắng được bỏ qua. TID bắt đầu từ 1 và tăng theo thứ tự các dòng giao dịch hợp lệ.
- Item được hiểu là số nguyên. Item trùng trong cùng giao dịch được loại trước khi đếm; các giao dịch giống hệt nhau vẫn là những giao dịch khác nhau.
- Item trong giao dịch và trong itemset output được sắp tăng dần; kết quả được sắp từ điển để so sánh tái lập được.
- Nếu `minsup` lớn hơn số giao dịch, output rỗng hợp lệ. `minsup <= 0`, item không phải số nguyên hoặc token sai định dạng phải báo lỗi.
- Output của chương trình dự kiến mỗi dòng là `item1 item2 ... #SUP: count`. Khi đối chiếu SPMF, chuẩn hóa cả hai output thành ánh xạ itemset -> support trước khi so sánh.

Đây là quy ước triển khai của nhóm để nhất quán giữa test, CLI, benchmark, đối chiếu SPMF và báo cáo. SPMF CLI nhận `minsup` theo phần trăm; với $N$ giao dịch và ngưỡng tuyệt đối $k$, truyền phần trăm nằm trong khoảng $(k-1)/N < p \le k/N$. Để tránh truyền đúng biên do sai số số thực, dùng $p = 100(k-0.5)/N$ phần trăm (với $1 \le k \le N$), rồi kiểm tra support biên trên output. Đã kiểm tra với toy $N=5$: `30%` giữ itemset support 2, còn `41%` loại chúng; `40%` cũng giữ support 2. Với `k > N`, kết quả đúng là rỗng và không cần chạy SPMF.

## Môi trường

- Julia 1.11.4 được ghim cho notebook Colab và đã cài trong `%LOCALAPPDATA%\\Programs\\Julia-1.11.4\\bin\\julia.exe`. Juliaup trong terminal hiện tại mặc định dùng Julia 1.12.6; cả hai đều đáp ứng `Project.toml` compat 1.9.
- Julia project chỉ dùng standard libraries `Random` và `Test`; không có dependency Julia bên thứ ba. Notebook tải Excel bằng pandas và cài `openpyxl` trong Colab cho bước preprocessing.
- SPMF tham chiếu cần Java; Eclipse Temurin JRE 25 đã được cài vì JAR SPMF hiện tại yêu cầu bytecode Java 25. JAR tải từ trang chính thức đang ở release v2.69; dòng thống kê của Eclat trong JAR báo phiên bản thuật toán v2.65.
- JAR tham chiếu nằm ngoài repository tại `%LOCALAPPDATA%\\SPMF\\spmf.jar`.
- Lệnh chạy test từ thư mục này: `julia --project=. test/runtests.jl`.

## Chạy hiện tại

Từ thư mục `Group_ID/`:

```powershell
julia --project=. demo.jl --minsup 2 data/toy/toy_transactions.txt output.txt
julia --project=. test/runtests.jl
julia --project=. benchmarks/run_benchmarks.jl --input data/toy/toy_transactions.txt --minsup 2,3 --repeats 3 --output results/toy.csv
julia --project=. benchmarks/compare_spmf.jl data/benchmark/retail.txt 2000 88162
julia --project=. benchmarks/run_all_benchmarks.jl
julia --project=. benchmarks/run_all_spmf_comparisons.jl
julia --project=. benchmarks/run_scalability.jl data/benchmark/retail.txt 2026 results/retail_scalability.csv
julia --project=. benchmarks/run_width_experiment.jl
julia --project=. apps/market_basket.jl --minsup 500 --minconf 0.3 --labels data/application/online_retail/item_names.tsv data/application/online_retail/online_retail_transactions.txt results/online_retail_rules.txt
```

Benchmark runner khởi chạy process Julia riêng cho từng biến thể/lượt để ghi `process_peak_rss_bytes`; số đo này bao gồm overhead runtime/biên dịch của một process mới. `allocated_bytes` là tổng bytes cấp phát của lần chạy đã đo, không phải peak RAM. Không dùng benchmark toy để kết luận hiệu năng; chạy trên benchmark thật và ghi thông tin máy.

`compare_spmf.jl` ánh xạ support tuyệt đối $k$ trên $N$ giao dịch sang phần trăm SPMF bằng $100(k-0.5)/N$, rồi canonicalize item order trước khi so itemset/support. Retail tại `minsup=2000` đã khớp SPMF: 45/45, 0 mismatch. Pilot thời gian tại điểm đó (Juliaup 1.12.6, medians của 3 lần): vector 0.0571 s / 69.46 MB allocated / 330.37 MB peak RSS; BitVector 0.2535 s / 266.59 MB allocated / 497.07 MB peak RSS. Trên Chess tại `minsup=2877`, 622 itemset khớp giữa hai biến thể; median vector 0.0139 s / 28.27 MB allocated, BitVector 0.00315 s / 9.13 MB allocated. Kết quả pilot cho thấy lợi ích BitVector phụ thuộc mật độ dataset, không phải tối ưu phổ quát.

Ứng dụng giỏ hàng dùng UCI Online Retail có `Description`, khác file benchmark FIMI Retail bị ẩn danh. Notebook biến invoice thành giao dịch theo chính sách ở `data/application/online_retail/README.md`. Pilot local (`minsup=500`, `minconf=0.3`) tạo 231 frequent itemsets và 78 luật; top-10 được lưu trong `results/online_retail_top10_minconf_0.3_minsup_500.txt`. Lift lớn cho thấy đồng xuất hiện đáng chú ý, không chứng minh quan hệ nhân quả.

## Lộ trình và tiêu chí hoàn thành

### Mốc 0 - Chốt quy ước và môi trường

- [x] Chốt `minsup` là số giao dịch nguyên dương, không làm tròn/chuyển đổi; itemset phổ biến khi support `>= minsup`.
- [x] Chốt cách chuẩn hóa: bỏ dòng trắng, TID 1-based theo thứ tự dòng hợp lệ, loại item lặp trong một giao dịch, giữ giao dịch trùng, item là số nguyên và sắp tăng dần.
- [x] Cài Julia 1.11.4 (đáp ứng Julia 1.9+) và Juliaup 1.12.6; chạy test scaffold bằng cả hai runtime.
- [x] Cài Eclipse Temurin JRE 25 và SPMF v2.69 ngoài repository; kiểm tra CLI Eclat chạy trên toy dataset.
- [x] Ghi cấu hình máy: MSI Pulse GL66 11UDK, Intel i7-11800H, 16 logical processors, 15.71 GiB RAM; Julia 1.11.4/1.12.6, Temurin JRE 25.0.5.1, SPMF v2.69 (Eclat v2.65).
- [x] Chọn `Sys.maxrss()` trong process Julia riêng cho peak RSS; ghi rõ số đo gồm runtime/biên dịch và tách khỏi `allocated_bytes`.

**Hoàn tất khi:** Julia chạy được và phép so sánh ngưỡng/định dạng support đã được xác nhận với lệnh SPMF tham chiếu.

### Mốc 1 - Đọc bài báo và viết đặc tả

Đọc `zaki2000.pdf`, tập trung phần vertical tid-list, lattice/prefix equivalence classes, bottom-up search và phần cài đặt tìm frequent 1-/2-itemsets. Tự viết giả mã, sơ đồ dữ liệu và giải thích được mỗi phép giao, điều kiện dừng, thứ tự duyệt. Bài báo trình bày thêm các biến thể/chiến lược khác; phạm vi bản đầu của nhóm là Eclat baseline đã chốt, không phải toàn bộ MaxEclat, Clique hay TopDown.

- [ ] Ghi giả mã bằng lời của nhóm và trích dẫn bài báo.
- [ ] Ghi rõ các quyết định triển khai, đặc biệt thứ tự item/prefix và định dạng output.

**Hoàn tất khi:** mọi thành viên giải thích được thuật toán mà không phụ thuộc vào mã nguồn tham chiếu.

### Mốc 2 - Baseline đúng trước khi tối ưu

- [x] Đọc file SPMF: mỗi dòng không rỗng là một giao dịch; chuẩn hóa item trong giao dịch theo quy ước phía trên và báo lỗi rõ với giá trị sai định dạng.
- [x] Chuyển dữ liệu ngang sang tid-list dọc; tính frequent 1-itemsets.
- [x] Cài đặt phép giao hai vector TID đã sắp xếp và tính support bằng độ dài kết quả.
- [x] Cài prefix classes, mở rộng bottom-up và cắt nhánh khi support dưới ngưỡng.
- [x] Xuất mọi frequent itemset cùng support, không chỉ maximal itemsets.
- [x] Thêm CLI nhận `--minsup COUNT INPUT.txt [OUTPUT.txt]`.

**Hoàn tất khi:** test toy tính tay khớp 100%, output ổn định và chạy được từ dòng lệnh. Baseline hiện đã qua test toy và đối chiếu SPMF trên một cấu hình toy.

### Mốc 3 - Kiểm thử tự động và đối chiếu SPMF

- [x] Viết unit test cho giao dịch rỗng, item trùng trong một giao dịch, itemset không phổ biến, support sát ngưỡng và dữ liệu sai định dạng.
- [x] Tạo ít nhất 5 CSDL nhỏ/khác nhau làm oracle test tự động.
- [x] Chuẩn hóa thứ tự itemset/output và so từng itemset/support với SPMF trên toy: 7/7 khớp; `minsup=2` trên 5 giao dịch dùng `30%` cho SPMF.
- [x] Lưu output tham chiếu SPMF của toy tại `data/toy/spmf_eclat_minsup2.txt` và thêm regression test.
- [x] Đối chiếu 4 benchmark × 5 ngưỡng tuyệt đối với SPMF: 20/20 cấu hình khớp từng itemset/support, 0 mismatch; kết quả và thời gian/bộ nhớ SPMF ở `results/spmf_correctness.csv`.

Lệnh kiểm thử dự kiến: `julia --project=. test/runtests.jl`.

**Hoàn tất khi:** toàn bộ toy tests pass và kết quả so với SPMF khớp hoàn toàn; mọi sai lệch được phân tích.

### Mốc 4 - Tối ưu BitVector có đo lường

- [x] Giữ vector TID làm baseline không đổi.
- [x] Thêm biến thể BitVector cho tid-list và phép giao.
- [x] Pilot Retail đã đo 5 ngưỡng tuyệt đối, 3 lần mỗi biến thể; ở `minsup=2000`, median vector khoảng 0.057 s / 69.46 MB allocated / 330.37 MB peak RSS; BitVector khoảng 0.253 s / 266.59 MB allocated / 497.07 MB peak RSS.
- [x] Đo vector/BitVector trên cả 4 dataset, 5 mức `minsup` mỗi bộ, 3 lần lặp; CSV thô và median summary nằm trong `results/`.
- [x] Output vector và BitVector giống nhau trong toàn bộ benchmark ladder; đối chiếu vector với SPMF cũng 20/20 khớp.
- [x] Đã quan sát trade-off theo density: bitset thắng rõ ở Chess/Accidents; vector có lợi ở Retail/T10I4D100K. Cần diễn giải số liệu đầy đủ trong báo cáo.

**Hoàn tất khi:** có số liệu trước/sau và giải thích tác động của dữ liệu thưa/dày.

### Mốc 5 - Benchmark và thực nghiệm

- [x] Chọn 4 benchmark có thống kê khớp đề: Retail, Chess, Accidents, T10I4D100K. Mushroom mirror hiện có 8,416 giao dịch thay vì 8,124 như đề nên tạm loại khỏi kết quả chính.
- [x] Đã chạy vector/BitVector với 5 mức × 3 lần trên 4 dataset. Ladder: Retail `2000,1750,1500,1250,1000`; Chess `2877,2796,2717,2637,2557`; Accidents `306165,289156,272146,255137,238128`; T10I4D100K `5000,4500,4000,3500,3000`.
- [x] Correctness: toàn bộ itemset/support so với SPMF trên 4 bộ × 5 ngưỡng, 0 mismatch.
- [x] Thời gian theo 5 giá trị `minsup`: đã lưu cho vector, BitVector và SPMF; cần dựng biểu đồ/viết phân tích trong báo cáo.
- [x] Số lượng frequent itemset theo `minsup` đã được lưu cho cả hai biến thể; cần viết phân tích dày/thưa trong báo cáo.
- [x] Peak RSS và allocated bytes đã được đo tại các mức support của benchmark; cần tổng hợp và diễn giải trong báo cáo.
- [x] Scalability trên Retail với 10%, 25%, 50%, 75%, 100% giao dịch; seed 2026, `minsup=ceil(10% * subset size)`.
- [x] Độ dài giao dịch tổng hợp 10, 20, 40, 80 items với transaction count/item universe cố định, seed cố định; số liệu tại `results/transaction_width.csv`.
- [x] Lưu raw CSV/median summaries, lệnh chạy, phiên bản Julia/JVM/SPMF, cấu hình máy, dataset source/checksum; UCI app preprocessing được tái lập trong notebook.
- [x] Đề xuất các tối ưu tiếp theo dựa trên số liệu (adaptive tidset, reuse buffer/pool, galloping intersection) trong `results/analysis.md`.

### Mốc 6 - Ứng dụng 1: giỏ hàng

- [x] Dùng UCI Online Retail có tên mặt hàng; mỗi invoice là một giao dịch. FIMI Retail tiếp tục là benchmark.
- [x] Notebook tái tạo transaction từ UCI; Eclat của nhóm sinh frequent itemsets.
- [x] Tự sinh luật, lọc `minconf`, tính support/confidence/lift và xuất top-10 theo lift.
- [x] Ghi pilot kết quả và lưu top-10; báo cáo cuối cần giải thích các luật với ngữ cảnh kinh doanh và cảnh báo không suy ra nhân quả.
- [x] CLI nhận `minsup`, `minconf`, đường dẫn transaction và mapping; kiểm thử trên toy và UCI Online Retail.

### Mốc 7 - Quyết định ứng dụng 2

Chưa có dữ liệu đã mã hóa phù hợp không có nghĩa là phải tự bịa dữ liệu. Có thể bắt đầu từ dữ liệu genome/protein công khai rồi tự viết bước chuyển đổi xác định, có seed nếu có ngẫu nhiên và giải thích rõ item/transaction. Một lựa chọn có thể quản lý được là mỗi chuỗi/mẫu sinh học thành một transaction, item là k-mer/motif sau khi chốt quy tắc mã hóa với người hướng dẫn. Nhược điểm là cần nguồn dữ liệu có nhãn/ngữ cảnh và người có thể giúp diễn giải pattern.

Hướng ảnh cần thêm trích đặc trưng, codebook và k-means nên thường tốn công hơn, đồng thời phải xác nhận thư viện tiền xử lý được phép. Hướng log hệ thống nằm trong nhóm lựa chọn của Ứng dụng 1 trong đề, không tự động thay thế Ứng dụng 2. Nếu cả hai hướng sinh học/ảnh không khả thi, hỏi giảng viên xin duyệt một ứng dụng khác trước khi triển khai.

- [ ] Khảo sát nguồn dữ liệu và kiểm tra điều khoản sử dụng.
- [ ] Thử mã hóa một mẫu nhỏ và đánh giá liệu itemset có diễn giải được không.
- [ ] Xin giảng viên duyệt hướng/dataset trước khi đầu tư pipeline đầy đủ.

### Mốc 8 - Demo, repository và báo cáo

- [ ] Hoàn thiện README: thành viên, cài đặt, lệnh chạy, ví dụ, link Colab, nguồn dữ liệu và output test lần cuối.
- [ ] Notebook Colab dùng kernel Python để cài Julia và gọi project; chạy sạch từ đầu đến cuối.
- [ ] Đưa repository lên GitHub public, commit có lịch sử rõ ràng; host benchmark lớn bên ngoài repo theo quy định và ghi link.
- [ ] Viết `docs/Report.pdf` bằng tiếng Việt, IEEE conference format, 10-15 trang (không tính tài liệu tham khảo/phụ lục), có bài báo gốc và ít nhất 3 tài liệu liên quan.
- [ ] Đảm bảo mọi hình/bảng có caption và được nhắc trong nội dung; giải thích biến trong công thức.
- [ ] Nộp duy nhất link repository trên Moodle và chuẩn bị vấn đáp.

## Cấu trúc

```text
Group_ID/
├── README.md
├── Project.toml
├── src/
│   ├── EclatProject.jl
│   ├── algorithm/
│   │   └── eclat.jl
│   ├── structures.jl
│   └── utils.jl
├── tests/
│   ├── test_correctness.jl
│   └── test_benchmark.jl
├── test/
│   └── runtests.jl
├── data/
│   ├── toy/
│   └── benchmark/
├── notebooks/
│   └── demo.ipynb
└── docs/
    └── Report.pdf (tạo sau khi hoàn thành báo cáo; không phải placeholder)
```

## Tài liệu nền

- Mohammed J. Zaki, “Scalable Algorithms for Association Mining,” *IEEE Transactions on Knowledge and Data Engineering*, 12(3), 2000. DOI: [10.1109/69.846291](https://doi.org/10.1109/69.846291). Bản PDF được cung cấp trong workspace ở `../zaki2000.pdf`.
- SPMF chỉ dùng làm implementation tham chiếu và nguồn định dạng/dataset theo yêu cầu đồ án.

## Liêm chính học thuật

Eclat và phần xử lý luật trong repository được viết mới dựa trên mô tả thuật toán/bài báo và yêu cầu đồ án; không sao chép mã SPMF hoặc GitHub. Đề cho phép AI hỗ trợ viết code nếu sinh viên hiểu và giải thích được; mọi thành viên cần tự đọc, kiểm tra và luyện bảo vệ từng quyết định thiết kế trong vấn đáp.
