# Dữ liệu ứng dụng k-mer hemoglobin

Snapshot chứa tám bản ghi hemoglobin động vật có vú đã được duyệt (reviewed) từ UniProtKB/Swiss-Prot: ba chuỗi alpha và năm chuỗi beta, thuộc người, bò, bò yak hoang dã và chuột. Các bản ghi được lấy ngày 2026-11-27 từ các endpoint FASTA REST chính thức của UniProt:

- `https://rest.uniprot.org/uniprotkb/P69905.fasta`
- `https://rest.uniprot.org/uniprotkb/P01966.fasta`
- `https://rest.uniprot.org/uniprotkb/P01942.fasta`
- `https://rest.uniprot.org/uniprotkb/P68871.fasta`
- `https://rest.uniprot.org/uniprotkb/P02070.fasta`
- `https://rest.uniprot.org/uniprotkb/P02072.fasta`
- `https://rest.uniprot.org/uniprotkb/P02088.fasta`
- `https://rest.uniprot.org/uniprotkb/P02089.fasta`

Mỗi bản ghi FASTA là một giao dịch. Mỗi k-mer liên tiếp phân biệt gồm các amino acid chuẩn (`ACDEFGHIKLMNPQRSTVWY`) là một item; các lần lặp trong cùng protein chỉ tính một lần. Bỏ qua cửa sổ có amino acid mơ hồ (`B`, `X`, `Z`, `J`, `U` hoặc `O`); bộ phân tích báo lỗi với ký tự khác. Ứng dụng khai thác riêng chuỗi alpha và beta, báo cáo support tuyệt đối và tỷ lệ support trong nhóm, đồng thời giới hạn itemset ở độ dài hai để xử lý được các chuỗi có tính bảo tồn cao. Đây là phân tích đồng xuất hiện mang tính thăm dò, không phải bằng chứng về chức năng sinh hóa hay quan hệ nhân quả. Do hai nhóm nhỏ và mất cân bằng, không khái quát tỷ lệ support ra quần thể động vật có vú.

Chạy ứng dụng từ `Group_ID/`:

```powershell
julia --project=. apps/protein_motifs.jl --k 3 --minsup 2 data/application/hemoglobin/hemoglobin_mammals.fasta results/hemoglobin_k3_minsup2
```

Các tệp đầu ra là `alpha_itemsets.tsv`, `beta_itemsets.tsv` và `kmer_support_comparison.tsv`. `minsup` là số protein tuyệt đối và được áp dụng riêng cho từng nhóm. Snapshot được commit để kiểm thử và minh họa không cần mạng. Có thể tải lại các accession để đối chiếu chú giải UniProt hiện tại; nội dung snapshot được cố định để tái lập kết quả.

SHA-256 của snapshot: `B2601F310E8A83FB3596BE6523088F92BA14B90F95918D851C4BA835B4C6AB6F`.