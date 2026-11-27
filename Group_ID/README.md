# Group_ID – Eclat bằng Julia

## Quy ước thuật ngữ

Tài liệu dự án viết bằng tiếng Việt. Các thuật ngữ tiếng Anh được giữ nhất quán khi cần: **support** (độ hỗ trợ), **minsup** (ngưỡng support tối thiểu), **confidence** (độ tin cậy), **minconf** (ngưỡng confidence tối thiểu), **TID-list** (danh sách mã giao dịch), **BitVector** (vector bit), **baseline** (bản chuẩn để so sánh), **benchmark** (bộ dữ liệu chuẩn), **runtime** (thời gian chạy), **peak RSS** (dung lượng bộ nhớ vật lý đỉnh của tiến trình), **allocated bytes** (tổng byte được cấp phát), **scalability** (khả năng mở rộng), **lift** (mức tăng liên kết so với giả định độc lập), **toy database** (CSDL nhỏ minh họa), **snapshot** (bản dữ liệu được cố định), **accession** (mã bản ghi sinh học), **k-mer** (đoạn liên tiếp gồm k ký tự), **pipeline** (chuỗi bước xử lý). Tên thuật toán, thư viện, cột CSV và định dạng đầu vào/đầu ra được giữ nguyên để tương thích.

Đồ án khai thác tập phổ biến (Frequent Itemset Mining, FIM), cài đặt Eclat từ mô tả trong bài báo gốc của Zaki (2000), so sánh vector TID với BitVector, đối chiếu SPMF, và áp dụng vào giỏ hàng cùng k-mer hemoglobin.

## Thông tin nhóm và liên kết nộp bài

| Họ và tên | MSSV | Phần việc |
|---|---|---|
| Nguyễn Hồng Phúc | 22127333 | [Điền đóng góp] |
| Nguyễn Anh Tuấn | 19127615 | [Điền đóng góp] |

- GitHub public: [Itemset_Project](https://github.com/phucphuc72411-boop/Itemset_Project)
- Google Colab: [Mở notebook từ nhánh `main`](https://colab.research.google.com/github/phucphuc72411-boop/Itemset_Project/blob/main/Group_ID/notebooks/demo.ipynb)
- Nguồn dữ liệu benchmark: [bộ dữ liệu trên Hugging Face](https://huggingface.co/datasets/stephent9/Lab1_Frequent_Itemset_Mining); nguồn gốc, thống kê và SHA-256 ghi trong [`data/benchmark/README.md`](data/benchmark/README.md).

## Phạm vi đã chốt

- Thuật toán: Eclat, tự cài đặt từ bài báo; không sao chép mã SPMF hay cài đặt FIM có sẵn.
- Bản chuẩn: TID-list dạng vector đã sắp xếp, phân hoạch theo prefix (lớp tương đương tiền tố), tìm kiếm từ dưới lên.
- Tối ưu đã đánh giá: BitVector so với vector TID trên cùng đầu vào và cùng cấu hình.
- Đối chiếu: SPMF chỉ là bản cài đặt tham chiếu để so độ đúng và hiệu năng.
- Benchmark: FIMI Retail cùng Chess, Accidents và T10I4D100K.
- Ứng dụng 1: phân tích giỏ hàng trên UCI Online Retail để có tên sản phẩm; FIMI Retail giữ vai trò benchmark (bộ này không có tên item).
- Ứng dụng 2: khai thác k-mer trên hemoglobin alpha/beta ở động vật có vú. Snapshot UniProt đã duyệt (reviewed), quy tắc mã hóa, giới hạn mẫu và checksum được ghi trong `data/application/hemoglobin/README.md`.

## Quy ước dữ liệu và support

- `minsup` là **số giao dịch tối thiểu**, không phải tỷ lệ; CLI nhận số nguyên dương.
- Một itemset là phổ biến khi `support >= minsup`.
- Mỗi dòng không rỗng là một giao dịch; dòng trắng được bỏ qua. TID bắt đầu từ 1 và tăng theo thứ tự các dòng giao dịch hợp lệ.
- Item được hiểu là số nguyên. Item trùng trong cùng giao dịch được loại trước khi đếm; các giao dịch giống hệt nhau vẫn là những giao dịch khác nhau.
- Item trong giao dịch và itemset đầu ra được sắp tăng dần; kết quả được sắp từ điển để so sánh tái lập được.
- Nếu `minsup` lớn hơn số giao dịch, đầu ra rỗng là hợp lệ. `minsup <= 0`, item không phải số nguyên hoặc token sai định dạng phải báo lỗi.
- Đầu ra của chương trình có mỗi dòng dạng `item1 item2 ... #SUP: count`. Khi đối chiếu SPMF, chuẩn hóa hai đầu ra thành ánh xạ itemset → support trước khi so sánh.

Đây là quy ước triển khai của nhóm để nhất quán giữa kiểm thử, CLI, benchmark, đối chiếu SPMF và báo cáo. CLI của SPMF nhận `minsup` theo phần trăm; với $N$ giao dịch và ngưỡng tuyệt đối $k$, tỷ lệ đầu vào cần nằm trong khoảng $(k-1)/N < p \le k/N$. Để tránh truyền đúng biên do sai số số thực, dùng $p = 100(k-0.5)/N$ phần trăm (với $1 \le k \le N$), rồi kiểm tra support đầu ra. Đã kiểm tra với toy database có $N=5$: `30%` giữ itemset support 2, còn `41%` loại chúng; `40%` cũng giữ support 2. Với `k > N`, kết quả đúng là rỗng và không cần chạy SPMF.

## Môi trường

- Julia 1.11.4 được ghim cho notebook Colab và đã cài trong `%LOCALAPPDATA%\\Programs\\Julia-1.11.4\\bin\\julia.exe`. Juliaup trong terminal hiện tại mặc định dùng Julia 1.12.6; cả hai đều đáp ứng `Project.toml` compat 1.9.
- Dự án Julia chỉ dùng thư viện chuẩn `Random` và `Test`; không có dependency Julia bên thứ ba. Notebook dùng pandas và cài `openpyxl` trong Colab để đọc Excel ở bước tiền xử lý.
- SPMF tham chiếu cần Java; Eclipse Temurin JRE 25 đã được cài vì JAR SPMF hiện tại yêu cầu bytecode Java 25. JAR tải từ trang chính thức đang ở release v2.69; dòng thống kê của Eclat trong JAR báo phiên bản thuật toán v2.65.
- JAR tham chiếu nằm ngoài repository tại `%LOCALAPPDATA%\\SPMF\\spmf.jar`.
- Lệnh chạy test từ thư mục này: `julia --project=. test/runtests.jl`.

### Kết quả kiểm thử gần nhất

Đã chạy `julia --project=. test/runtests.jl` trên Julia 1.12.6 và Julia 1.11.4. Cả hai lần đều qua 73 assertion:

```text
Kiểm tra khởi tạo dự án                       1/1
Eclat với TID-list dạng vector                8/8
Chuẩn hóa dữ liệu đầu vào                     1/1
Năm CSDL nhỏ so với kết quả vét cạn           10/10
Vào/ra giao dịch SPMF                         4/4
Độ đo luật kết hợp và minconf                 13/13
Đọc FASTA protein và mã hóa k-mer             18/18
CLI ứng dụng motif protein                    13/13
Kiểm tra nhanh benchmark vector/BitVector      5/5
Tổng cộng                                     73/73
```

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
julia --project=. apps/protein_motifs.jl --k 3 --minsup 2 data/application/hemoglobin/hemoglobin_mammals.fasta results/hemoglobin_k3_minsup2
```

Bộ chạy benchmark khởi chạy tiến trình Julia riêng cho từng biến thể/lượt để ghi `process_peak_rss_bytes`; số đo này bao gồm chi phí runtime/biên dịch của một tiến trình mới. `allocated_bytes` là tổng byte được cấp phát trong lần chạy đã đo, không phải RAM đỉnh. Không dùng dữ liệu toy để kết luận hiệu năng; hãy chạy trên bộ dữ liệu chuẩn và ghi thông tin máy.

`compare_spmf.jl` ánh xạ support tuyệt đối $k$ trên $N$ giao dịch sang phần trăm SPMF bằng $100(k-0.5)/N$, rồi chuẩn hóa thứ tự item trước khi so itemset/support. Retail tại `minsup=2000` khớp SPMF: 45/45, không sai khác. Kết quả đo tại điểm đó (Juliaup 1.12.6, trung vị 3 lần): vector 0,0571 giây / 69,46 MB cấp phát / 330,37 MB RSS đỉnh; BitVector 0,2535 giây / 266,59 MB cấp phát / 497,07 MB RSS đỉnh. Trên Chess tại `minsup=2877`, hai biến thể cùng tìm 622 itemset; trung vị vector 0,0139 giây / 28,27 MB cấp phát, BitVector 0,00315 giây / 9,13 MB cấp phát. Lợi ích BitVector phụ thuộc mật độ dữ liệu, không phải tối ưu phổ quát.

Ứng dụng giỏ hàng dùng UCI Online Retail có `Description`, khác tệp benchmark FIMI Retail đã ẩn danh. Notebook biến hóa đơn thành giao dịch theo quy tắc ở `data/application/online_retail/README.md`. Lần chạy thử (`minsup=500`, `minconf=0.3`) tạo 231 itemset phổ biến và 78 luật; 10 luật có lift cao nhất được lưu trong `results/online_retail_top10_minconf_0.3_minsup_500.txt`. Lift lớn cho thấy đồng xuất hiện đáng chú ý, không chứng minh quan hệ nhân quả.

Ứng dụng protein dùng tám bản ghi UniProt/Swiss-Prot (3 alpha, 5 beta). Mỗi protein là một giao dịch; mỗi k-mer chuẩn phân biệt là một item; `minsup=2` được áp dụng riêng theo nhóm và itemset giới hạn tối đa hai item để kiểm soát tổ hợp. Lần chạy `k=3` tạo 448 k-mer phân biệt, 6.779 itemset alpha và 15.402 itemset beta. `results/hemoglobin_k3_minsup2/` lưu itemset và bảng tỷ lệ support alpha/beta. Đây là pipeline minh họa, không đại diện cho quần thể hay chứng minh chức năng sinh học; xem nguồn, checksum và giới hạn mẫu trong README dữ liệu.

## Lộ trình và tiêu chí hoàn thành

### Mốc 0 - Chốt quy ước và môi trường

- [x] Chốt `minsup` là số giao dịch nguyên dương, không làm tròn/chuyển đổi; itemset phổ biến khi support `>= minsup`.
- [x] Chốt cách chuẩn hóa: bỏ dòng trắng, TID 1-based theo thứ tự dòng hợp lệ, loại item lặp trong một giao dịch, giữ giao dịch trùng, item là số nguyên và sắp tăng dần.
- [x] Cài Julia 1.11.4 (đáp ứng Julia 1.9+) và Juliaup 1.12.6; chạy kiểm tra khởi tạo dự án trên cả hai runtime.
- [x] Cài Eclipse Temurin JRE 25 và SPMF v2.69 ngoài repo; kiểm tra CLI Eclat trên CSDL toy.
- [x] Ghi cấu hình máy: MSI Pulse GL66 11UDK, Intel i7-11800H, 16 luồng logic, RAM 15,71 GiB; Julia 1.11.4/1.12.6, Temurin JRE 25.0.5.1, SPMF v2.69 (Eclat v2.65).
- [x] Chọn `Sys.maxrss()` trong tiến trình Julia riêng để đo RSS đỉnh; ghi rõ số đo gồm runtime/biên dịch và tách khỏi `allocated_bytes`.

**Hoàn tất khi:** Julia chạy được và phép so sánh ngưỡng/định dạng support đã được xác nhận với lệnh SPMF tham chiếu.

### Mốc 1 - Đọc bài báo và viết đặc tả

Đọc `zaki2000.pdf`, tập trung vào biểu diễn TID-list dọc, lưới itemset/lớp tương đương tiền tố, tìm kiếm từ dưới lên và cách tìm itemset phổ biến kích thước một/hai. Tự viết giả mã, sơ đồ dữ liệu và giải thích từng phép giao, điều kiện dừng, thứ tự duyệt. Bài báo trình bày thêm các biến thể/chiến lược; phạm vi hiện tại là Eclat bản chuẩn đã chọn, không phải toàn bộ MaxEclat, Clique hay TopDown.

- [x] Ghi giả mã bằng lời của nhóm và trích dẫn bài báo trong [`docs/algorithm_spec.md`](docs/algorithm_spec.md).
- [x] Ghi rõ các quyết định triển khai, thứ tự item/prefix, support, giới hạn độ dài và chi phí trong [`docs/algorithm_spec.md`](docs/algorithm_spec.md).

**Hoàn tất khi:** mọi thành viên giải thích được thuật toán mà không phụ thuộc vào mã nguồn tham chiếu.

### Mốc 2 – Bản chuẩn đúng trước khi tối ưu

- [x] Đọc tệp SPMF: mỗi dòng không rỗng là một giao dịch; chuẩn hóa item trong giao dịch theo quy ước phía trên và báo lỗi rõ với giá trị sai định dạng.
- [x] Chuyển dữ liệu ngang sang TID-list dọc; tính itemset phổ biến một item.
- [x] Cài đặt phép giao hai vector TID đã sắp xếp và tính support bằng độ dài kết quả.
- [x] Cài lớp tiền tố, mở rộng từ dưới lên và cắt nhánh khi support dưới ngưỡng.
- [x] Xuất mọi itemset phổ biến cùng support, không chỉ itemset cực đại.
- [x] Thêm CLI nhận `--minsup COUNT INPUT.txt [OUTPUT.txt]`.

**Hoàn tất khi:** dữ liệu toy tính tay khớp 100%, đầu ra ổn định và chạy được từ dòng lệnh. Bản chuẩn đã qua kiểm thử toy và đối chiếu SPMF trên một cấu hình.

### Mốc 3 – Kiểm thử tự động và đối chiếu SPMF

- [x] Viết kiểm thử đơn vị cho giao dịch rỗng, item trùng trong một giao dịch, itemset không phổ biến, support sát ngưỡng và dữ liệu sai định dạng.
- [x] Tạo ít nhất 5 CSDL nhỏ/khác nhau để làm oracle kiểm thử tự động.
- [x] Chuẩn hóa thứ tự itemset/đầu ra và so từng itemset/support với SPMF trên toy: khớp 7/7; `minsup=2` trên 5 giao dịch dùng `30%` cho SPMF.
- [x] Lưu đầu ra SPMF tham chiếu của toy tại `data/toy/spmf_eclat_minsup2.txt` và thêm kiểm thử hồi quy.
- [x] Đối chiếu 4 benchmark × 5 ngưỡng tuyệt đối với SPMF: 20/20 cấu hình khớp từng itemset/support, 0 mismatch; kết quả và thời gian/bộ nhớ SPMF ở `results/spmf_correctness.csv`.

Lệnh kiểm thử: `julia --project=. test/runtests.jl`.

**Hoàn tất khi:** toàn bộ toy tests pass và kết quả so với SPMF khớp hoàn toàn; mọi sai lệch được phân tích.

### Mốc 4 – Đo lường tối ưu BitVector

- [x] Giữ vector TID làm bản chuẩn không đổi.
- [x] Thêm biến thể BitVector cho TID-list và phép giao.
- [x] Đo Retail tại 5 ngưỡng tuyệt đối, 3 lần mỗi biến thể; ở `minsup=2000`, trung vị vector khoảng 0,057 s / 69,46 MB cấp phát / 330,37 MB RSS đỉnh; BitVector khoảng 0,253 s / 266,59 MB cấp phát / 497,07 MB RSS đỉnh.
- [x] Đo vector/BitVector trên cả 4 bộ dữ liệu, 5 mức `minsup` mỗi bộ, 3 lần lặp; CSV thô và bảng trung vị nằm trong `results/`.
- [x] Đầu ra vector và BitVector giống nhau trong toàn bộ dãy benchmark; đối chiếu vector với SPMF cũng khớp 20/20 cấu hình.
- [x] Đã quan sát đánh đổi theo mật độ: bitset thắng rõ ở Chess/Accidents; vector có lợi ở Retail/T10I4D100K. Phân tích chi tiết nằm trong báo cáo.

**Hoàn tất khi:** có số liệu trước/sau và giải thích tác động của dữ liệu thưa/dày.

### Mốc 5 – Bộ dữ liệu chuẩn và thực nghiệm

- [x] Chọn 4 bộ benchmark có thống kê khớp đề: Retail, Chess, Accidents, T10I4D100K. Bản mirror Mushroom hiện có 8.416 giao dịch thay vì 8.124 như đề nên không đưa vào kết quả chính.
- [x] Đã chạy vector/BitVector với 5 mức × 3 lần trên 4 bộ dữ liệu. Dãy `minsup`: Retail `2000,1750,1500,1250,1000`; Chess `2877,2796,2717,2637,2557`; Accidents `306165,289156,272146,255137,238128`; T10I4D100K `5000,4500,4000,3500,3000`.
- [x] Độ đúng: toàn bộ itemset/support khớp SPMF trên 4 bộ × 5 ngưỡng, không sai khác.
- [x] Thời gian theo 5 giá trị `minsup` đã lưu cho vector, BitVector và SPMF; biểu đồ và phân tích nằm trong báo cáo.
- [x] Số itemset phổ biến theo `minsup` đã lưu cho cả hai biến thể và được phân tích theo dữ liệu dày/thưa trong báo cáo.
- [x] RSS đỉnh và tổng byte cấp phát đã đo tại các mức support benchmark, được phân biệt và diễn giải trong báo cáo.
- [x] Khả năng mở rộng trên Retail với 10%, 25%, 50%, 75%, 100% giao dịch; seed 2026, `minsup=ceil(10% * số giao dịch tập con)`.
- [x] Độ rộng giao dịch tổng hợp 10, 20, 40, 80 item với số giao dịch/tập item tiềm năng cố định, seed cố định; số liệu tại `results/transaction_width.csv`.
- [x] Lưu CSV thô/bảng trung vị, lệnh chạy, phiên bản Julia/JVM/SPMF, cấu hình máy, nguồn dữ liệu/mã băm; tiền xử lý UCI được tái lập trong notebook.
- [x] Đề xuất các tối ưu tiếp theo dựa trên số liệu (tidset thích ứng, tái sử dụng vùng đệm/pool, phép giao galloping) trong `results/analysis.md` và báo cáo.

### Mốc 6 - Ứng dụng 1: giỏ hàng

- [x] Dùng UCI Online Retail có tên mặt hàng; mỗi invoice là một giao dịch. FIMI Retail tiếp tục dùng làm benchmark.
- [x] Notebook tái tạo giao dịch từ UCI; Eclat của nhóm sinh itemset phổ biến.
- [x] Tự sinh luật, lọc `minconf`, tính support/confidence/lift và xuất top-10 theo lift.
- [x] Lưu kết quả; báo cáo giải thích cụm luật trong ngữ cảnh kinh doanh và cảnh báo không suy ra nhân quả.
- [x] CLI nhận `minsup`, `minconf`, đường dẫn tệp giao dịch và bản đồ tên item; kiểm thử trên toy và UCI Online Retail.

### Mốc 7 – Ứng dụng 2: motif protein

- [x] Chọn hướng hemoglobin alpha/beta; snapshot tám accession đã duyệt từ UniProtKB/Swiss-Prot, nguồn và checksum được ghi lại.
- [x] Mỗi protein là một giao dịch; item là k-mer chuẩn phân biệt; bỏ qua cửa sổ có amino acid mơ hồ.
- [x] Thêm bộ đọc FASTA, mã hóa ID ổn định, CLI Julia, đầu ra support/số đếm/tỷ lệ và kiểm thử offline trên 20 chuỗi tổng hợp.
- [x] Chạy Eclat trên snapshot, lưu kết quả ứng dụng trong `results/hemoglobin_k3_minsup2/`, và kiểm tra cả hai biến thể trên fixture.
- [x] Nhóm đã xác nhận hướng hemoglobin và bộ dữ liệu với giảng viên.
- [ ] Các thành viên tự kiểm tra, diễn giải và chuẩn bị bảo vệ kết quả trước khi nộp; tỷ lệ support trên snapshot nhỏ không đại diện cho loài hay chứng minh quan hệ nhân quả.

### Mốc 8 – Minh họa, kho mã nguồn và báo cáo

- [x] README có cài đặt, lệnh chạy, ví dụ, nguồn dữ liệu, kết quả test gần nhất và chỗ trống để điền thành viên/URL.
- [x] Điền họ tên/MSSV hai thành viên đã cung cấp; để trống phần đóng góp để nhóm tự bổ sung.
- [x] Đưa repository lên GitHub public: https://github.com/phucphuc72411-boop/Itemset_Project.
- [ ] Đẩy các cập nhật mới nhất trong working tree lên GitHub; bản README công khai hiện chưa phản ánh một số thay đổi tài liệu gần đây.
- [x] Tạo liên kết mở notebook công khai từ GitHub trên Colab; liên kết luôn đọc tệp ở nhánh `main`.
- [ ] Chạy notebook sạch từ kernel mới sau khi đồng bộ mã nguồn mới nhất lên GitHub; kiểm tra lại đường dẫn Colab.
- [ ] Xác nhận lịch sử commit cuối và host benchmark lớn bên ngoài repo theo quy định.
- [x] Tạo bản thảo `docs/Report.pdf` bằng tiếng Việt theo bố cục hội nghị IEEE: 11 trang nội dung (không tính tài liệu tham khảo), bài gốc và ít nhất 3 bài liên quan được trích dẫn; nhóm xác nhận đã đọc cả ba công trình liên quan.
- [ ] Nhóm hiệu đính bản thảo trước khi nộp.
- [x] Báo cáo có chú thích hình/bảng, dẫn hình trong văn bản và giải thích biến trong công thức.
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
    ├── Report.md
    ├── Report.pdf
    ├── ieee.css
    └── build_report.ps1
```

## Tài liệu nền

- Mohammed J. Zaki, “Scalable Algorithms for Association Mining,” *IEEE Transactions on Knowledge and Data Engineering*, 12(3), 2000. DOI: [10.1109/69.846291](https://doi.org/10.1109/69.846291). Bản PDF được cung cấp trong workspace ở `../zaki2000.pdf`.
- SPMF chỉ dùng làm implementation tham chiếu và nguồn định dạng/dataset theo yêu cầu đồ án.

## Liêm chính học thuật

Eclat và phần xử lý luật trong repository được viết mới dựa trên mô tả thuật toán/bài báo và yêu cầu đồ án; không sao chép mã SPMF hoặc GitHub. Đề cho phép AI hỗ trợ viết code nếu sinh viên hiểu và giải thích được; mọi thành viên cần tự đọc, kiểm tra và luyện bảo vệ từng quyết định thiết kế trong vấn đáp.
