# ClownEdit 1.0.37 — FB: phủ gradient tái tạo; Messenger: soi model vòng 2

ClownEdit là tweak riêng của anh (gói `com.anhdang.clownedit`), tách từ phần
Anonymous / "chú hề" của ZUS: sửa nội dung tin nhắn **chỉ trên máy mình** để
quay màn hình troll — người kia vẫn thấy tin gốc, máy chủ không đổi gì.

## 1.0.37 thay đổi gì so với 1.0.36

Facebook: lớp phủ thành container gradient + chữ — gradient
dọc 6 sọc lấy trung vị nền hai bên khối chữ, ghim theo chữ
gốc; lui về màu phẳng khi không lấy được sọc. Messenger:
soi model vòng 2 — ivar các lớp cha, attributes của property
chứa text/body/message, đọc KVC message/messageBody + dump
đối tượng dưới, dump handler + cached object của cell.

## 1.0.36 thay đổi gì so với 1.0.35

Vòng SOI của đường A (anh chốt): dump cấu trúc đối tượng
_messageRow của overlay ấn giữ + MSGMessageRowCell — ivar
(tên/kiểu/độ dài chuỗi), properties, method liên quan
text/row — tìm trường chữ LightSpeed tự đo và móc nối model
từ cell. Chỉ đọc, không đổi hành vi. Facebook giữ 1.0.35.

## 1.0.35 thay đổi gì so với 1.0.34

Facebook: pixel đơn lẻ nhảy màu trên bài nền trang trí
(#FFF288/#000000/#1C1C1C cho cùng một bản sửa) — nay lấy
TRUNG VỊ dải vành quanh khối chữ và GHIM theo chữ gốc.
Messenger: ngòi layoutSubviews của 1.0.34 dao động ~13
vòng/giây (đặt lại → giãn lại → layout lại) — gỡ, về trạng
thái yên của 1.0.33; hướng sâu cho Messenger chờ anh chốt.

## 1.0.34 thay đổi gì so với 1.0.33

Log 1.0.33 bắt tại trận: nhãn giữ chữ mới dài 46 trong khung
{106,22} của chữ gốc trong khi các lớp chứa vẫn giãn 297x57 —
Messenger chạy lại layout nội dung mà không đặt lại chữ, nên
không nhịp giãn cũ nào được kích hoạt. soi-ve cũng làm sạch
khâu vẽ (không ghi đè hàm vẽ, không clip). 1.0.34: 
layoutSubviews của MDSLabel làm ngòi AN TOAN — chỉ đo nhanh
(chiều cao cần ở bề rộng hiện tại vượt khung > 1.5pt) rồi hẹn
nhịp giãn trễ +0.05s qua cờ gộp; không đổi khung trong lượt
layout (bài học 1.0.24). Kèm chặn đệm lệch cho bubble.
Facebook giữ nguyên 1.0.33.

## 1.0.33 thay đổi gì so với 1.0.32

Facebook (thay thật, tìm trong code): chiều cao lớp phủ lấy
theo fit.height = kích thước chữ GỐC — chữ mới dài hơn là
dòng dưới vượt khung, bị cắt. Nay đo riêng chữ mới, lớp phủ
cao theo nó; log ghi thêm "cao phu". Messenger (soi tiếp):
khung đã chứng đúng/bền mà chữ vẫn hiện ít — nhịp kiểm chứng
nay ghi "soi-ve": khung vẽ chữ thực tế của nhãn, lineBreak,
chuỗi khung + cờ clip của view cha, MDSLabel có ghi đè hàm
vẽ không. Gộp nguyên 1.0.32 + 1.0.31.

## 1.0.32 thay đổi gì so với 1.0.31

Log soi Messenger (phiên trên 1.0.30) trả lời hết: (1)
sizeThatFits: không bao giờ được gọi — cửa đo ở tầng view
đóng hẳn. (2) Tấm nền bong bóng là MSGMessageBubbleView, view
ANH EM của body, chứa UIView + MDSGeneratedImageView (ảnh
bong bóng) — mọi bản co giãn trước chỉ giãn cụm chữ nên nền
không đổi. 1.0.32 tính phần đệm của bubble quanh body rồi
giãn/thu bubble + các lớp phủ kín bên trong nó cùng lúc với
body. (3) Khung giãn giữ bền giữa các lần dựng hình (kiểm
chứng sau 1.5 giây); số dòng đã mở khoá (soDong=0). Facebook
giữ nguyên 1.0.31.

## 1.0.31 thay đổi gì so với 1.0.30

Anh báo vẫn "nền đen khi thay chữ". Log 1.0.30: cả hai lớp phủ
đều lấy nen=#252728 — hoặc là nền tối thật (FB giao diện tối),
hoặc màu tối rò rỉ (giao diện sáng) mà cổng 0.08 không chặn
được (độ sáng ~0.145); và nền bong bóng bình luận có thể là lớp
anh-em của lớp chữ, chuỗi đi lên không bao giờ thấy. 1.0.31
cắt đứt đoán mò: vẽ lại layer của chính cell vào bitmap nhỏ
và đọc pixel thật ngay sát mép trái khối chữ (dự phòng: ngay
trên khối chữ). Thất bại mới quay về chuỗi lớp + cổng màu. Dòng
DA PHU ghi thêm nguồn màu (px/lop) và chế độ giao diện.
Messenger giữ nguyên 1.0.29.

## 1.0.30 thay đổi gì so với 1.0.29

Log FB 1.0.29: lớp phủ đáp đúng cả bài feed (167 → 186) lẫn
bình luận (72 → 79). Hai lỗi còn lại: (1) nền đen một số chỗ —
1.0.30 thêm cổng màu khi lấy nền (giao diện sáng bỏ màu
gần-đen, tối bỏ gần-trắng; áp cho cả chuỗi layer lẫn chuỗi
view) và ghi màu nền #RRGGBB vào dòng DA PHU để kết tội đúng
chỗ nếu còn; (2) cỡ chữ đo lệch theo trạng thái khung (cùng
bản sửa: ~15pt lúc dựng dở, ~20pt khi ổn định) — ghim cỡ lớn
nhất đã đo cho mỗi chữ gốc và tái sử dụng. Messenger giữ
nguyên 1.0.29, chờ log phía Messenger để đi tiếp đường sâu.

## 1.0.29 thay đổi gì so với 1.0.28

Anh chốt đào đường sâu (15:02). Bản này là BẢN SOI theo kế
hoạch soi-trước-làm-sau: chỉ ghi log, không đổi hành vi đo kích
thước. Ba câu hỏi: (1) có ai gọi sizeThatFits: trên MDSLabel /
MSGMessageBodyView khi hiển thị không; (2) menu method đo kích
thước của ba lớp then chốt (dump tên method một lần); (3) lớp
nào mang nền bong bóng thật và khung của nó (dump cây khung kèm
alpha nền, 2 lần). Kèm kiểm chứng: sau khi giãn khung 1.5s đọc
lại xem khung có giữ nguyên không. Sửa thật duy nhất (đường vá
hiện tại): mở khoá số dòng — CEFitBubbleLabelToText đặt
numberOfLines = 0; toàn bộ code trước giờ chưa bao giờ đặt số
dòng, mà nhãn khoá 1 dòng thì khung cao bao nhiêu cũng chỉ vẽ 1
dòng (khớp log 1.0.28: khung đã đặt 273×61 mà chữ vẫn cắt).
Facebook giữ nguyên 1.0.28.

## 1.0.28 thay đổi gì so với 1.0.27

Gộp hai phía theo log 1.0.27 và báo cáo của anh. Messenger
(đường vá an toàn): ngưỡng bỏ qua lần giãn nâng 1.0 → 1.5pt (log
có dòng lệch đúng 1.0pt trượt qua ngưỡng cũ) và thêm một lượt áp
bản sửa +0.9s khi cell vào cửa sổ, bắt kịp lần LightSpeed đặt
lại khung lúc cuộn dừng — giảm giật và cửa sổ "bị ẩn". Facebook:
(a) nền lớp phủ lấy gần-trước-xa-sau — chuỗi layer trong cell
rồi tới chính cell — thay vì leo từ cell.superview lên và nhận
trúng lớp chứa đen (hết nền đen); (b) cỡ chữ đo lại bằng cách
thử cỡ 12–44 cho chữ gốc, chọn cỡ có chiều cao đo được gần nhất
chiều cao khung FBRichTextLayer (hết chữ to thành nhỏ xíu, kể cả
sau khi tắt mở lại app).

## 1.0.27 thay đổi gì so với 1.0.26

Tin tốt ở 1.0.24 (anh báo 13:56): Facebook sửa được chữ thật —
chọn văn bản, sửa, lưu đều chạy. Lỗi duy nhất anh chỉ ra: nút Lưu
nằm ở dưới bảng sửa (xếp dọc dưới ô nhập) nên bị bàn phím che khi
ô nhập đang mở. Đúng ý anh: 1.0.27 đưa cả ba nút lên thanh trên
của bảng sửa — Huỷ và Lưu ở góc phải trên (Lưu sát góc, đậm),
Khôi phục gốc ở góc trái trên; bàn phím chỉ che phía dưới nên
không nút nào bị che nữa. Phần còn lại (icon, tiêu đề, ô nhập)
đẩy xuống dưới thanh nút. Messenger và module Facebook giữ
nguyên 1.0.26.

## 1.0.26 thay đổi gì so với 1.0.25

Anh báo thêm (13:39): (1) "nền của chữ" không theo — đúng: các
bản trước chỉ giãn nhãn chữ và khung body, còn tấm nền bong bóng
(view/layer nền nằm trong body, Messenger vẽ riêng) vẫn giữ cỡ cũ
nên chữ tràn ra ngoài nền. 1.0.26 đồng bộ cả nền: mọi view
con/layer con của body có khung trùng khớp khung body cũ (tấm nền
full-bleed) đều được đổi theo cỡ mới. (2) "lúc mới vô bị giật, có
lúc ẩn luôn": nhịp giãn 0.05/0.35s của 1.0.25 để bong bóng kịp vẽ
ở cỡ cũ rồi mới nhảy — 1.0.26 giãn ngay ở tick đầu tiên sau khi
gán chữ (afterDelay 0) + một nhịp 0.2s; đồng thời bỏ qua lần giãn
nếu khung nhãn/body còn đang bằng 0 (cell chưa dựng hình xong —
giãn lúc này ra khung sai, là một nguồn của lỗi "ẩn luôn").
Facebook giữ nguyên module 1.0.24.

## 1.0.25 thay đổi gì so với 1.0.24

Lỗi 1.0.24 (anh báo 13:34–13:37): Messenger đứng đơ. Nguyên
nhân: hook layoutSubviews của MSGMessageBodyView + việc đổi
khung ngay trong lúc sắp xếp tạo vòng lặp layout — Messenger sắp
theo chữ gốc, module giãn theo chữ sửa, khung đổi làm phát sinh
lần sắp xếp mới, cứ thế mãi → đơ cả app.

1.0.25: (1) gỡ bỏ hook layoutSubviews hoàn toàn. (2) Co giãn
chuyển sang nhịp trễ: mỗi lần hook UILabel thay chữ (và mỗi lần
áp bản sửa), lên lịch co giãn sau +0.05s và +0.35s — lúc đó lần
sắp xếp của Messenger đã xong, không còn ai ghi đè, và việc đổi
khung không nằm trong lúc sắp xếp nên không tạo vòng lặp. Khi
cuộn, cell dựng lại thì hook lại kích hoạt nhịp trễ này. Facebook
giữ nguyên module 1.0.24.

## 1.0.24 thay đổi gì so với 1.0.23

Hai module thật trong một bản:

FACEBOOK — module sửa v1 qua màn hình chọn chữ (ý tưởng của anh
13:19, bằng chứng log 1.0.23 13:17): màn hình chọn chữ của
Facebook giữ toàn bộ đoạn chữ được ấn giữ trong biến
_attributedString của FBRichTextSelectionViewController.
- Điểm vào: màn hình chọn chữ xuất hiện → đọc _attributedString
  (chữ gốc) → hiện nút nổi "Sửa hiển thị" ở tầng cửa sổ.
- Bảng sửa: dùng lại bảng sửa của Messenger (nhãn đích = nil, chế
  độ Facebook): lưu vào kho theo chữ gốc.
- Áp lên feed: chữ trong cell do lớp C++ vẽ (FBRichTextLayer) nên
  không sửa trực tiếp được; thay vào đó phủ một lớp chữ mới
  (CATextLayer, nền màu feed, font/màu lấy từ _attributedString)
  đè đúng khung của FBRichTextLayer lớn nhất trong cell mà nội
  dung trợ giúp (accessibilityLabel) chứa chữ gốc. Lớp phủ nằm
  trong cell nên cuộn theo cell; cell tái sử dụng thì lớp phủ bị
  gỡ và đánh giá lại. Áp khi: lưu xong, đóng màn hình chọn chữ, và
  cell vào màn hình (chỉ khi kho có bản sửa).
- Cụm dò cell/component/layer cũ vẫn tắt (thủ phạm văng app).

MESSENGER — vì sao 1.0.19/1.0.23 chưa chữa xong lỗi chữ dài bị
cắt: mọi khung đặt từ nơi khác đều bị LightSpeed ghi đè ở lần
layout kế tiếp (nó tự tính khung theo chữ gốc). 1.0.24 chuyển vào
đúng điểm LightSpeed phải đi qua: hook layoutSubviews của
MSGMessageBodyView — ngay sau khi nó sắp xếp xong, nếu nhãn đang
giữ chữ sửa thì co giãn lại tại chỗ.

## 1.0.23 thay đổi gì so với 1.0.22

Hai việc trong một bản (anh dặn 13:07 fix luôn lỗi Messenger):

1. Messenger — sửa tận gốc lỗi chữ dài hiện không đủ: bản sửa co
giãn 1.0.19 chỉ chạy ở lúc lưu trong bảng sửa và lúc áp lại khi
cell vào lại màn hình. Nhưng bong bóng thật trong đoạn chat nhận
chữ sửa qua hook UILabel (Messenger tự gán lại chữ khi dựng hình)
— đường đó trước đây không co giãn, nên chữ dài vẫn bị ép vào
khung cũ. 1.0.23 gắn việc co giãn ngay sau mỗi lần hook thay chữ
(cả setText lẫn setAttributedText), và siết lại: chỉ co giãn khi
nhãn thật sự nằm trong MSGMessageBodyView.

2. Facebook — giữ nguyên vòng dò màn hình chọn chữ của 1.0.22.

## 1.0.22 thay đổi gì so với 1.0.21

Anh chốt 2026-12-06 13:06: "tìm cách fix sửa dc đi em" — phải sửa
được trên Facebook. Đường dữ liệu ObjC đã hết (chữ nằm phía C++ ở
mọi tầng), nhưng còn một cửa chưa ai mở: khi anh ấn giữ một đoạn
chữ trên Facebook, chính Facebook mở màn hình chọn chữ riêng
(FBRichTextSelectionViewController) — màn hình đó bắt buộc phải
biết đoạn chữ đang chọn, và nó là code ObjC của Facebook.

1.0.22 chỉ làm một việc nhẹ và an toàn: khi màn hình chọn chữ xuất
hiện, mổ cấu trúc biến (ivar) của chính nó — tên biến, kiểu, và độ
dài của mọi chuỗi nó giữ (không ghi nội dung). Nếu chữ nằm ở đây
thì có đường đọc chữ gốc → mở bảng sửa → vẽ chữ mới đè lên đúng vị
trí đó (lớp vẽ đè nằm trong cell nên cuộn theo cell). Cụm máy dò
cũ (dò cell/component/layer) vẫn tắt — chính nó gây văng ở
1.0.19/1.0.20, đã kiểm chứng ở 1.0.21. Messenger giữ nguyên.

## 1.0.21 thay đổi gì so với 1.0.20

1.0.20 vẫn văng khi ấn giữ chữ trên Facebook (anh báo 12:41), dù
vòng dò layer đã viết lại an toàn — vậy thủ phạm nằm ở một chỗ
khác trong cụm máy dò của Facebook (dò component / đồ thị / layer),
không phải ở cách đọc layer. Đồng thời kết quả dò đã chốt: đồ thị
từ FBRichTextLayer chỉ 2 nút, 0 chuỗi — chữ của Facebook nằm phía
C++ ở mọi tầng (component, dữ liệu, lớp vẽ), đường ObjC đã hết.

1.0.21 tắt hết mọi hoạt động dò trong Facebook (module FB chỉ còn
nút tròn + bảng), Messenger giữ nguyên. Nếu bản này ấn giữ không
văng nữa thì thủ phạm chắc chắn nằm trong cụm dò — và cụm dò cũng
hết việc để làm. 

## 1.0.20 thay đổi gì so với 1.0.19

Lỗi anh báo 2026-12-06 11:26: Facebook văng khi ấn giữ chữ. Bằng
chứng đối chiếu: bản 1.0.16 anh ấn giữ bình thường
(FBRichTextSelectionViewController hiện 00:21:41, app sống tiếp,
mở bảng 00:21:50). Khác biệt duy nhất phía Facebook của 1.0.19 là
vòng dò layer (1.0.18 gộp vào): nó đi đọc trực tiếp cây layer của
cell mà không giữ (retain) từng layer — khi ấn giữ, Facebook thay
lại lớp vẽ của cell đó (chế độ chọn chữ), layer bị giải phóng giữa
lúc dò đang đọc nên văng app.

1.0.20 viết lại vòng dò layer an toàn: (1) gom toàn bộ layer vào
một mảng có retain trước, rồi mới đọc; (2) chỉ đọc property
"string" trên đúng lớp CATextLayer, không gọi selector mù trên
layer lạ; (3) dò sâu FBRichTextLayer — lớp vẽ chữ thật của
Facebook tìm thấy ở 1.0.19 (0 layer có "string", nhưng
FBRichTextLayer xuất hiện trong mọi cell có chữ): mổ cấu trúc ivar
của nó và dò đồ thị dữ liệu từ nó để tìm nơi giữ chữ. Messenger
giữ nguyên bản sửa co giãn 1.0.19.

## 1.0.19 thay đổi gì so với 1.0.18

Lỗi anh báo 2026-12-06 02:03 (log Messenger 01:58–02:00): sửa được
nhưng viết dài thì "không hiện đúng" — module chỉ gán chữ mới vào
nhãn, còn khung của nhãn, của MSGMessageBodyView và chiều cao cell
vẫn là kích thước Messenger đã tính cho chữ gốc ngắn; chữ dài bị
ép vào khung nhỏ nên bị cắt/xếp sai. Ví dụ của anh: tin gốc 2 từ,
sửa thành mấy chục từ thì ô tin nhắn phải tự co giãn như tin bình
thường.

1.0.19 thêm CEFitBubbleLabelToText: sau mỗi lần gán chữ (khi lưu
trong bảng sửa và khi áp lại lúc cuộn), đo lại kích thước chữ bằng
font của nhãn, co giãn body view + nhãn theo đúng phần đệm
Messenger đã đặt, neo phải với tin gửi đi, và giãn chiều cao các
khung chứa tới cell. Khôi phục chữ gốc thì đo lại theo chữ gốc nên
bong bóng tự co về. Kèm theo nguyên vòng dò layer của Facebook từ
1.0.18 (bản đó build xong nhưng chưa giao, gộp vào đây để anh chỉ
cài một lần).

## 1.0.18 thay đổi gì so với 1.0.17

Kết quả 1.0.17 trên máy (log 01:56): đồ thị dữ liệu từ
DataSourceItem chỉ có 2 nút — item giữ đúng một ivar _item là
CKCoalescedSpecComponent, và component không giữ chuỗi nào. Toàn
bộ đồ thị đối tượng ObjC với tới được từ cell feed KHÔNG chứa chữ:
dữ liệu spec nằm ở phía C++ (ivar không phải đối tượng ObjC) nên
các vòng dò theo ivar không nhìn thấy được.

Bề mặt cuối cùng chưa dò: lớp vẽ. Sau khi component dựng xong,
chữ được vẽ vào cây layer bên trong CKComponentRootView của cell
(CATextLayer giữ chuỗi qua property "string" — đọc/ghi được).
1.0.18 đi dọc cây layer của root view (tìm qua ivar _rootView
hoặc quét subview theo tên class), ghi mọi layer có chuỗi kèm độ
dài. Nếu chữ nằm ở đây thì có đường sửa thật: gán lại chuỗi mới
cho layer ở lần cell dựng hình. Messenger giữ nguyên.

## 1.0.17 thay đổi gì so với 1.0.16

Kết quả 1.0.16 trên máy (log 00:21): đã vào được cây component
thật — feed: CKCollectionInternalComponent với các nhánh
CKCoalescedSpecComponent; bình luận: cây 26 nút qua
CKComponentTree._rootComponent. Nhưng không một chuỗi ký tự nào
nằm trong ivar của component: kiến trúc "spec" của FB chỉ chứa
khung bố cục trong component, chữ thật nằm ở lớp dữ liệu phía sau
(spec/model GraphQL — FBMem*) mà các vòng dò trước chưa đi vào. Log
cũng thấy ấn giữ trên chữ FB mở FBRichTextSelectionViewController
+ menu sửa chữ hệ thống.

1.0.17 thêm vòng dò ĐỒ THỊ DỮ LIỆU: từ DataSourceItem của cell
feed, model gốc bình luận và component gốc bình luận, đi theo mọi
ivar dạng đối tượng (không chỉ component), ghi mọi chuỗi ký tự tìm
thấy kèm đường đi class/ivar. Bỏ qua các lớp nhiễu (Logger/
Analytics/WeakContainer/view/layer). Tối đa 600 nút/gốc. Messenger
giữ nguyên.

## 1.0.16 thay đổi gì so với 1.0.15

Kết quả 1.0.15 trên máy (log 00:05): dump gọn làm việc — bố cục
thật của các lớp khoá lộ rõ: CKComponentHostingView KHÔNG giữ
component gốc trực tiếp, nó giữ _componentGenerator
(CKComponentGenerator) và _tree (CKComponentTree); CKCollectionView-
Cell giữ _associatedObject là CKCollectionComponentDataSourceItem
và _rootView là CKComponentRootView; FBCommentStreamHostingView
giữ _dataModel là FBCommentStreamRootComponentModel. Cả ba vòng dò
trước đều dừng ở cửa này vì hàm đọc component chưa đệ quy qua lớp
Tree/Generator/Item.

1.0.16: hàm đọc component đệ quy thêm vào mọi giá trị ivar có
class bắt đầu bằng "CK"; dump gọn ghi thêm độ dài khi giá trị ivar
là chuỗi; dump chuyên sâu một lần mỗi lớp cho 4 đối tượng khoá
(CKComponentTree, CKComponentGenerator,
CKCollectionComponentDataSourceItem,
FBCommentStreamRootComponentModel). Messenger giữ nguyên.

## 1.0.15 thay đổi gì so với 1.0.14

Kết quả 1.0.14 trên máy (log 22:56): các lượt dò chạy và ghi log
đầy đủ nhưng vẫn 0 cây component ở mọi nơi. Ba nguyên nhân đọc được
từ log: (1) hàm tìm hosting view chỉ nhận diện class đúng tên
CKComponentHostingView, trong khi bên trong cell là class con/tên
khác; (2) hàm đọc component chỉ thử property "component" + quét
ivar tìm giá trị CKComponent — trong khi bằng chứng ở màn hình bình
luận cho thấy kiểu chứa thật là ivar kiểu UIView nhưng giá trị là
FBCommentStreamHostingView (hosting view nằm trong ivar của view
cha); (3) dump bố cục dùng hàm chung quá dài dòng (riêng properties
của UIView là 498 mục) nuốt hết ngân sách log RAM 300 dòng, phần
đầu dump của cell bị đẩy khỏi log xuất ra.

1.0.15: nhận diện hosting view theo lớp cha (chứa
CKComponentHostingView trong cây thừa kế) hoặc tên chứa
"HostingView"; đọc component thêm cửa "currentComponent" và đệ quy
vào hosting view nằm trong ivar; dump bố cục riêng cho Facebook —
chỉ ivar dạng đối tượng, dừng trước các lớp hệ thống, không liệt kê
properties; chỉ dò cell có class chứa FB/CK/Component (bỏ nhiễu cell
hệ thống); nâng trần log RAM lên 900 dòng. Messenger giữ nguyên.

## 1.0.14 thay đổi gì so với 1.0.13

Kết quả 1.0.13 trên máy (log 22:43): module chạy trong Facebook
588.1.0 nhưng cả 6 lượt dò đều "0 hosting view" — vòng dò tìm view
con CKComponentHostingView trong cell, trong khi kiến trúc thật là
CELL CHÍNH LÀ nơi chứa component (FBComponentHostingCollectionView-
Cell, CKCollectionViewCell). Màn hình bình luận thì có
CKComponentHostingView thật (cây view của FBCommentStreamView-
Controller) nhưng lượt dò ở đó không chạy ra dòng nào.

1.0.14: đọc component gốc ngay trên cell và contentView của nó
trước khi tìm view con; giới hạn dò theo từng lớp cell (3 lần/lớp,
tổng 12); dump bố cục ivar của từng lớp host một lần để thấy
component/model nằm ở ivar nào; walkFacebookRootView ghi dòng "bắt
đầu dò" trước mọi cổng thoát sớm — hết hộp đen. Vẫn chỉ ghi tên
class + độ dài chuỗi.

## 1.0.13 thay đổi gì so với 1.0.12

Messenger đã chốt ở 1.0.12 (sửa được, nút hiện mọi lần ấn giữ, lưu
và khôi phục chạy). 1.0.13 mở mặt trận Facebook bằng một vòng DÒ
(chưa sửa): Facebook vẽ chữ bằng ComponentKit — chữ của bài viết và
bình luận nằm trong cây component bên trong CKComponentHostingView
chứ không nằm trong UILabel. Khi một cell của Facebook vào cửa sổ
(tối đa 6 gốc mỗi phiên, trễ 0.6s cho component dựng xong), bản này
đi dọc cây component của từng hosting view: ghi class của từng
component và ĐỘ DÀI của mọi ivar dạng chuỗi ký tự nó giữ (không ghi
nội dung) — tìm "hộp chứa chữ" của bài viết. Màn hình bình luận
(class chứa "Comment") xuất hiện lần đầu cũng được dò tương tự.
Cách dùng để dò có kết quả: mở Facebook, cuộn feed qua vài bài có
chữ, mở một mục bình luận, ấn giữ một bình luận, rồi xuất log trong
bảng ClownEdit của Facebook.

## 1.0.12 thay đổi gì so với 1.0.11

Test 1.0.11 trên máy (log 21:05): **lần đầu tiên sửa được thật** —
ấn giữ → nút nổi ở tầng cửa sổ LSAppWindow → chạm nút → tìm thấy
MDSLabel dài 12 trong overlay → bảng sửa mở → kho có 1 bản sửa.
Nhưng sau đó ấn giữ lại không hiện nút nữa ("sửa dc 1 cái xong ấn nó
ko lên nữa"). Nguyên nhân nằm ngay trong hook UIViewController: việc
bắt overlay + gắn nút bị đặt sau cổng firstTime (mỗi lớp VC chỉ xử lý
ở lần xuất hiện đầu tiên trong phiên) — từ lần ấn giữ thứ hai, hook
trả về sớm nên không gắn nút, không cập nhật overlay.

1.0.12 đưa việc bắt overlay + gắn nút ra trước cổng firstTime (chạy
mọi lần overlay xuất hiện); phần dump chẩn đoán vẫn giữ firstTime
cho log gọn. Mọi cơ chế còn lại giữ nguyên 1.0.11.

## 1.0.11 thay đổi gì so với 1.0.10

Test 1.0.10 trên máy (log 19:45): **hết văng** — phiên chạy tiếp hơn
một phút sau lần ấn giữ, cả ba nghi phạm của 1.0.9 đã cắt đúng. Nút
nổi **hiện thật** trong overlay (dòng nut-sua + cây view đếm được
UIButton của mình). Nhưng **chạm vào nút không chạy gì**: không một
dòng editPillTapped nào dù handler ghi log ở mọi nhánh — cái chạm
không bao giờ tới được nút. Nguyên nhân: overlay có sẵn
_tapGestureRecognizer gắn trên view của nó (dump 1.0.8); recognizer
kiểu tap mặc định cancelsTouchesInView=YES sẽ huỷ dãy chạm của view
con khi nó nhận diện, mà nút 1.0.10 nằm trong cây view của overlay
nên bị nuốt.

1.0.11 chỉ đổi chỗ đặt nút: nút là view con trực tiếp của **cửa sổ
chứa overlay** (overlay.view.window), thêm sau cùng nên vẫn nằm trên,
nhưng thuộc nhánh cây khác — recognizer của overlay không quan sát
được chạm vào nút. Vị trí giữ nguyên (giữa, sát đáy màn hình). Nút
được giữ bằng biến toàn cục và tự gỡ khi overlay đóng / bảng sửa mở.
Mọi cơ chế còn lại giữ nguyên 1.0.10.

## 1.0.10 thay đổi gì so với 1.0.9

Test 1.0.9 trên máy: phiên đầu vô hiệu vì công tắc app Messenger đang
TẮT (module nằm im, log ghi rõ); bật lại đúng công tắc thì **ấn giữ
trong đoạn chat làm VĂNG Messenger**. Ba thứ 1.0.9 thêm vào đúng đường
ấn giữ đều là nghi phạm: (a) móc heightForRowAtIndexPath trên
MSGContextMenu — lớp có thể không cài sẵn method này, móc vào có thể
làm bảng gọi %orig không tồn tại; (b) numberOfRows +1 trong khi code
nội bộ của Messenger có thể lặp theo số đó trên mảng _menuItems chỉ
có 4 phần tử; (c) swizzle didSelect trên lớp delegate + dump bố cục
MSGMessageRow trong dump overlay.

1.0.10 cắt cả ba và đổi điểm vào:

- **Bỏ hẳn** hook MSGContextMenu, bỏ swizzle, bỏ dump messageRow.
- **Nút nổi "Sửa hiển thị"**: chỉ xuất hiện khi overlay ấn giữ đang
  mở (gắn vào view của overlay, dưới cùng màn hình, tự gỡ khi overlay
  đóng) — không đụng vào menu/gesture/dữ liệu của Messenger.
- Chạm nút: đọc nhãn bong bóng từ _messageContentView/_messageRowCell
  của overlay (đường đọc đã chứng minh), dựng bảng sửa, chờ overlay
  đóng 0,35 giây rồi trình bày bảng sửa từ controller trên cùng.
- Giữ nguyên: bảng sửa + kho bản sửa, áp sửa trễ theo cell, các vòng
  dò làm kênh chẩn đoán.

## 1.0.9 thay đổi gì so với 1.0.8

Test 1.0.8 trên máy (log bảng xuất 2026-12-05 19:05) trả lời nốt hai
câu hỏi cuối: **chữ bong bóng là MDSLabel font 17** ở đường
MSGMessageRowCell > … > MSGMessageBodyView > MDSLabel (chỉ bắt được ở
vòng dò trễ 0,6 giây), và **overlay ấn giữ giữ thẳng tin nhắn bị ấn**
qua _messageRowCell (cell thật), _messageRow (model),
_messageContentView; MSGContextMenu giữ _menuItems/_menuView/_delegate.

1.0.9 viết module sửa thật từ hai dữ kiện đó:

- **Chêm hàng vào menu gốc**: móc dataSource của MSGContextMenu, cộng
  1 hàng "Sửa hiển thị" vào cuối mục 0 (kèm móc chiều cao hàng để
  tránh đụng mảng items của họ ở hàng thừa).
- **Bắt chạm hai đường**: MSGContextMenu tự làm delegate thì hook
  Logos bắt; delegate là lớp khác thì swizzle IMP của
  tableView:didSelectRowAtIndexPath: trên đúng lớp delegate đó
  (runtime, ghi log, mỗi lớp một lần).
- **Mở bảng sửa đúng tin nhắn**: đọc _messageContentView /
  _messageRowCell từ overlay, tìm MDSLabel trong MSGMessageBodyView,
  lấy chữ đang hiện làm gốc (tra ngược kho nếu đang là bản sửa), trình
  bày bảng sửa quen thuộc từ chính overlay. Lưu xong bảng sửa tự gắn
  lại chữ mới cho nhãn.
- **Áp bản sửa khi cuộn**: cell MSGMessageRowCell vào cửa sổ được hẹn
  0,35 giây sau đó áp kho bản sửa lên mọi UILabel trong
  MSGMessageBodyView — bổ sung cho hook UILabel sẵn có (phòng khi
  MDSLabel ghi đè setText).
- Dump overlay của 1.0.8 được bổ sung: lớp delegate của bảng menu,
  MSGContextMenu có tự làm didSelect không, bố cục lớp của
  MSGMessageRow (dự phòng cho khoá sửa theo định danh tin nhắn sau này).

## 1.0.8 thay đổi gì so với 1.0.7

Test 1.0.7 trên máy (log bảng xuất 2026-12-05 18:54): ba kết luận dứt
khoát. **(1) Dump menu gốc thành công trọn vẹn** — menu ấn giữ là
UITableView thường, dataSource MSGContextMenu, mục 0 có 3 hàng + mục 1
có 1 hàng, ô MSGContextMenuTableViewCell (reuse context_menu_cell),
độ dài tiêu đề 7/8/12/4 → chêm thêm hàng "Sửa hiển thị" qua dataSource
là khả thi. **(2) Chữ bong bóng vẫn chưa lộ vì dò quá sớm** —
MSGMessageRowCell lúc mới vào cửa sổ còn rỗng (cao 0, 1 nút), nội dung
LightSpeed dựng sau; các bề mặt chữ bắt được (MDSLabel font 12–13, dài
5/6/17) chỉ là nhãn giờ + dải "tin nhắn mới". **(3) Cử chỉ riêng không
nổ một lần nào** (0 dòng chẩn đoán) — lớp MSGScrollGestureView phủ lên
danh sách nuốt hết ấn giữ cho menu gốc; đường cử chỉ riêng chết hẳn ở
Messenger, module sửa phải đi qua menu gốc.

1.0.8 dò nốt hai dữ kiện còn thiếu trước khi viết module sửa thật:

- **Dump bố cục lớp của overlay + menu**: khi menu ấn giữ hiện, ghi
  tên ivar + kiểu + properties của MSGMessageLongPressOverlayView-
  Controller và của MSGContextMenu (kèm lớp của giá trị hiện tại đối
  với ivar object) — tìm chỗ nào giữ tin nhắn bị ấn giữ. Chỉ tên/kiểu,
  không đọc giá trị chữ.
- **Dò cell trễ 0,6 giây**: mỗi cell trong danh sách tin nhắn được dò
  lại sau 0,6 giây kể từ khi vào cửa sổ (nội dung đã dựng xong); bề
  mặt chữ font ≥ 15 được đánh dấu `** UNG VIEN BONG BONG`.
- **Dò bản xem trước trong overlay**: đi sâu vào UIScrollView thuần
  của overlay (nơi đặt bản xem trước của tin nhắn bị ấn giữ) với cùng
  cờ đánh dấu ứng viên.

## 1.0.7 thay đổi gì so với 1.0.6

Test 1.0.6 trên máy (log bảng xuất 2026-12-05 18:27–18:29): **nút tròn
đã hiện trong Messenger** — gắn thành công vào LSAppWindow, tự gắn lại
lần 2 khi Messenger thay cửa sổ khởi động; bảng mở được 3 lần; công tắc
sửa đọc BẬT từ file; cử chỉ ấn giữ gắn được vào 50 nhãn. Nhưng **ấn giữ
trong đoạn chat lúc 18:29:10 chỉ mở menu gốc của Messenger**
(MSGMessageLongPressOverlayViewController + MSGContextMenu + khay
reaction) — bảng sửa không mở, không có dòng "mo bang sua". Cây view
trong đoạn chat cho dữ kiện cấu trúc đầu tiên: MSGThreadViewController →
MSGMessageListCollectionView với MSGMessageRowCell /
MSGMessageListMountableCell / MSGListContentHostingCollectionViewCell
(cell LightSpeed mountable), **không thấy UILabel ở tầng nông** — chữ
bong bóng khả năng cao không phải UILabel thường, cử chỉ đã gắn vào các
nhãn khác (tên/giờ) chứ chưa trúng bong bóng.

1.0.7 là vòng dò riêng trong đoạn chat (chưa đổi cách sửa):

- **Đi sâu ruột cell bong bóng**: 3 cell đầu tiên của mỗi lớp cell nằm
  trong MSGMessageListCollectionView được duyệt tới 16 tầng / 500 nút,
  ghi mọi bề mặt chữ — UILabel (độ dài + cỡ chữ + đường đi lớp class),
  CATextLayer (độ dài) — chỉ độ dài, không nội dung.
- **Chẩn đoán cử chỉ**: handler ấn giữ ghi mỗi lần được gọi (10 lần đầu
  + mọi lần Began): state, lớp nhãn, độ dài chữ, lớp cell chứa nó; các
  điểm dừng sớm (mất cửa sổ, chữ gốc rỗng) ghi rõ lý do.
- **Dump menu ấn giữ gốc**: khi MSGMessageLongPressOverlayViewController
  xuất hiện, chờ 0.4 giây rồi ghi cấu trúc menu (bảng/dataSource, số
  mục/hàng, lớp ô + độ dài nhãn trong ô) để bản sau chêm mục "Sửa hiển
  thị" vào chính menu của Messenger.

## 1.0.6 thay đổi gì so với 1.0.5

Test 1.0.5 trên máy (2026-12-05): **Facebook chứng minh sửa gốc rễ đã
thông** — bảng ghi "Nguồn cài đặt: file thang: /var/jb/var/mobile/..." và
công tắc đọc đúng từ file thật. Nhưng **Messenger vẫn không hiện nút
tròn** dù đã thoát hẳn mở lại; anh kiểm file log trong Documents của
Messenger: cả phiên 1.0.4 lẫn 1.0.5 đều có log nạp module nhưng **không
một dòng "đã gắn nút tròn" nào**. Kết luận: khâu gắn nút chết riêng ở
Messenger, và thiết kế cũ là một hộp đen — không có cửa sổ thì im lặng,
trùng tag thì lật cờ "đã gắn" giả, cửa sổ bị app thay giữa chừng thì nút
chết theo mà cờ không reset, văng lỗi thì `@catch` nuốt sạch.

1.0.6 viết lại khâu gắn nút theo kiểu hết mù:

- **Chọn cửa sổ riêng cho nút**: chỉ xét scene đang active ở foreground;
  ưu tiên cửa sổ key, kế đến cửa sổ mức thường còn thấy được, cuối cùng
  cửa sổ thấy được trên cùng — kèm chuỗi chẩn đoán (số scene, trạng thái,
  số cửa sổ) để khi chưa gắn được thì log nói rõ vì sao.
- **"Đã gắn" phải kiểm chứng sống**: nút được tính là đã gắn chỉ khi nó
  còn nằm trên một cửa sổ đang sống (kiểm `superview`/`window` mỗi lần);
  mất cửa sổ thì reset và gắn lại. Bỏ hẳn cờ lật theo `viewWithTag` (view
  lạ trùng tag 771201 cũng đánh lừa được bản cũ).
- **Mọi kết quả gắn đều ghi log** (thành công kèm lớp cửa sổ + số lần
  thử; chưa có cửa sổ; văng lỗi kèm tên lỗi) với tiết chế chống trùng
  lặp; thêm nhịp thử lại ở `DidBecomeActive` ngoài nhịp 1.2s và
  `viewDidAppear` như cũ.
- **Sửa mô tả gói** trong `control` (bản 1.0.5 mổ ra mới thấy vẫn còn
  nguyên đoạn chữ 1.0.4 — lỗi do lúc tăng version chỉ sửa số).

## 1.0.5 thay đổi gì so với 1.0.4

Test 1.0.4 trên máy (2026-12-05) cho ra **hai nửa sự thật**:

- **Facebook chạy tốt**: module nạp, nút tròn hiện, bảng trong app mở được,
  log xuất được từ trong app. Đo từ trong Facebook: ghi file Preferences
  THẤT BẠI, ghi `/var/tmp` THẤT BẠI, ghi **Documents của chính app OK**,
  kênh CFPreferences không tự kiểm chứng được — và trang Cài đặt vẫn ghi
  "chưa từng nạp".
- **Messenger**: sau khi thoát hẳn mở lại thì nút tròn hiện, module chạy
  (log Documents có đủ), nhưng bảng đọc **"sửa Messenger = TẮT"** dù anh đã
  bật công tắc. Anh đào Filza theo hướng dẫn và tìm ra gốc rễ: file
  `com.anhdang.clownedit.plist` nằm ở thư mục Preferences **phía jailbreak**
  (`/private/preboot/.../dopamine-.../procursus/var/mobile/Library/Preferences`,
  tức `/var/jb/var/mobile/Library/Preferences`) — nơi PreferenceLoader ghi
  trên máy rootless — trong khi module đọc qua CFPreferences chỉ thấy thư
  mục `/var/mobile/Library/Preferences` **trống rỗng**. Tức là công tắc ghi
  một nơi, module đọc một nơi: mọi giá trị đọc ra đều là mặc định (tổng
  BẬT, app BẬT, sửa TẮT) — trùng khớp 100% với mọi triệu chứng từ 1.0.1
  tới nay, kể cả heartbeat không bao giờ tới được trang Trạng thái.

1.0.5 sửa đúng gốc rễ đó (cùng bài ZUS đã chữa ở bản 1.1.2 của nó):

- **Đọc cài đặt thẳng từ file**: lúc nạp, module đọc thẳng file plist ở
  `/var/jb/var/mobile/Library/Preferences/com.anhdang.clownedit.plist`
  (dự phòng đường thường `/var/mobile/...`), giữ cả dict trong RAM; đọc
  công tắc tra trong dict này trước, CFPreferences chỉ còn là dự phòng
  cuối. Bảng trong app có thêm dòng **Nguồn cài đặt** và giá trị thật của
  `edit_messenger` trong file để đối chiếu.
- **Kho bản sửa chuyển vào Documents của chính app**
  (`ClownEditEdits.plist`) — kênh ghi/đọc đã đo là chạy từ trong app. Nút
  "Xoá mọi bản sửa" trong Cài đặt giờ gửi thêm thông báo Darwin riêng
  (`clearEdits`) để module tự dọn kho file này.
- **Công tắc sửa ngay trong bảng Messenger**: lưu vào
  `Documents/ClownEditPanel.plist`, **ưu tiên cao nhất và ăn ngay** — kênh
  dự phòng chắc chắn kể cả khi file cài đặt không tới được module.
- **Quét ghi dồn từng 100 dòng** vào mọi kênh (trước đây gom hết rồi ghi
  một lần ở cuối): Facebook ở 1.0.4 đổi pid ngay sau khi bấm Dò ngay trong
  bảng, nghi vòng quét làm sập app — từ bản này nếu sập thì log vẫn còn
  tới đúng chỗ sập để định vị.

Còn mở: TikTok vẫn chưa thấy nút tròn dù đã thoát hẳn mở lại (chưa kiểm
tra được container TikTok có file `ClownEdit.log` không — có file là module
đã vào mà chết khâu gắn nút, không có là chưa chích vào được TikTok).

## 1.0.4 thay đổi gì so với 1.0.3

Anh test 1.0.3 trên máy (2026-12-05): **Messenger hết văng** (khối sửa 1
đạt), nhưng **vẫn không có log nào, Trạng thái module vẫn ghi "chưa từng
nạp"** dù đã bật công tắc và mở app. Kết luận rút ra: module CÓ chạy trong
app (hết văng đúng theo thay đổi code là bằng chứng), nhưng **mọi kênh ghi
từ trong app ra ngoài đều bị chặn từ phía app** — ghi CFPreferences bị
cfprefsd chặn vì domain không thuộc app, ghi file trực tiếp ra thư mục
Preferences và `/var/tmp` cũng không qua được sandbox của app Meta. Trang
Cài đặt đọc đúng hết, chỉ là không có gì để đọc.

1.0.4 đổi hẳn đường chẩn đoán sang **bảng TRONG APP kiểu ZUS**:

- Mỗi app đích khi nạp sẽ hiện **nút tròn ClownEdit** nổi ở cạnh phải màn
  hình (ẩn được ngay trong bảng, ẩn là ẩn hết phiên đó).
- Bấm nút tròn mở **bảng trong app**: phiên bản tweak, phiên bản app, **giá
  trị công tắc module đọc được lúc nạp** (kiểm chứng luôn chiều đọc), trạng
  thái từng kênh ghi (file Preferences / `/var/tmp` / Documents của app:
  OK hay THẤT BẠI — từ 1.0.4 log ghi vào **cả ba đường** và ghi nhận từng
  đường), và **log RAM** module giữ ngay trong tiến trình (kênh chắc chắn).
- Trong bảng có **Dò ngay** (quét tại chỗ, xem kết quả ngay trong bảng) và
  **Xuất log** — ghi file vào thư mục tạm của app rồi mở bảng chia sẻ của
  chính app, đúng kênh ZUS dùng để gửi log ra ngoài.
- Phần dò và module sửa Messenger giữ nguyên như 1.0.3.

## 1.0.3 thay đổi gì so với 1.0.2

Anh test 1.0.2 trên máy (2026-12-05): **vẫn không tạo được log, Messenger vẫn
văng khi đang dùng**. Rà lại toàn bộ code thì thấy 2 lỗi thật, 1.0.3 sửa cả hai:

1. **Văng Messenger — lỗi trong 2 hook UILabel của module sửa.** Hai hook
   `setText:` / `setAttributedText:` không có cổng kiểm tra luồng chính: chúng
   chạy trên MỌI lần cấp chữ (kể cả từ luồng nền, mà giao diện Meta cấp chữ từ
   luồng nền rất nhiều) rồi leo cây superview, đọc cửa sổ, **gắn cử chỉ ấn giữ
   và bật tương tác** ngay trên đường nóng — thao tác UIKit ngoài luồng chính
   là hành vi không xác định. Tính chất sập cũng đổi khớp: 1.0.0 sập đúng mốc
   ~20 giây (nhịp quét), 1.0.2 sập "khi đang dùng" (đúng phần mới này).
   → 1.0.3: hai hook **chỉ thay chữ, chỉ trên luồng chính**, ngoài luồng chính
   cho qua nguyên vẹn; việc gắn cử chỉ chuyển sang hook `didMoveToWindow` của
   cell (luồng chính, một lần mỗi nhãn, lúc cell vào cửa sổ); và module sửa có
   **công tắc riêng `edit_messenger` MẶC ĐỊNH TẮT** — phần dò chạy độc lập,
   nếu Messenger lại văng thì tắt công tắc này là cô lập được ngay thủ phạm.
2. **Không tạo được log — kênh file chết ở app Meta.** Cả hai đường ghi file
   trực tiếp (thư mục Preferences và `/var/tmp`) đều không về được từ
   Messenger: Zalo cho ghi không có nghĩa là Meta cho ghi. Khi cả hai bị chặn,
   log rơi vào tmp riêng của app — nút Xuất trong Cài đặt không bao giờ đọc tới.
   → 1.0.3: **log chính lưu ngay trong vùng cài đặt dùng chung** (khoá
   `log_<app>`, tối đa 300 dòng/app, đi qua cfprefsd — cùng cơ chế với công tắc
   và heartbeat mà Cài đặt đọc được chắc chắn). Xem log / Xuất log đọc kênh này
   trước; file chỉ còn là kênh phụ. Xoá log dọn cả hai kênh.

Giữ nguyên từ 1.0.2: dò v2 không tự quét (chỉ quét khi bấm **Dò ngay** lúc app
đang mở), vòng quét đã kẹp bộ nhớ an toàn, heartbeat + trang **Trạng thái module**.

## Cách sửa tin trong Messenger (bản thử nghiệm)

Từ 1.0.5 có **hai cách bật** module sửa: công tắc "Bật module sửa
Messenger" trong Cài đặt (đọc thẳng từ file, có hiệu lực khi mở lại hẳn
Messenger) hoặc công tắc ngay trong bảng ClownEdit trong Messenger (ăn
ngay, ưu tiên hơn). Kho bản sửa nằm trong Documents của Messenger
(`ClownEditEdits.plist`) nên không còn phụ thuộc kênh cài đặt.

0. Vào **Cài đặt → ClownEdit** bật công tắc **"Bật module sửa Messenger"**
   (mặc định tắt), rồi **mở lại hẳn Messenger**.
1. Mở Messenger, vào một đoạn chat bất kỳ.
2. **Ấn giữ ~0.55 giây lên bong bóng chữ** (tin của mình hay của người ta đều
   được) → bảng sửa hiện ra, có mục **Bản gốc** (chỉ đọc) và ô **Nội dung hiển thị**.
3. Gõ nội dung mới → **Lưu**. Bong bóng đổi chữ ngay; cuộn đi cuộn lại vẫn giữ;
   thoát Messenger mở lại vẫn giữ (bản sửa lưu trên máy).
4. Muốn trả về gốc: ấn giữ lại bong bóng đó → **Khôi phục gốc**.
5. Muốn dọn sạch: **Cài đặt → ClownEdit → Xoá mọi bản sửa** → mở lại Messenger.

Giới hạn nói thẳng của bản này:

- Chỉ sửa **bong bóng chữ dạng nhãn (UILabel)** trong Messenger. Bong bóng nào
  Messenger vẽ bằng cơ chế khác (không phải UILabel) thì ấn giữ không mở được
  bảng sửa ở bản này — gửi log về, em làm tiếp theo đúng dữ liệu đó.
- Bản sửa gắn theo **đúng nội dung chữ gốc**: hai tin trùng nội dung y hệt nhau
  trong Messenger sẽ cùng hiện nội dung đã sửa.
- Chỉ sửa chữ — ảnh, sticker, tin thoại không sửa.

## Cách dò các app (cả 7 app, từ 1.0.4)

1. Mở app cần dò — sẽ thấy **nút tròn ClownEdit** nổi ở cạnh phải màn hình.
   (Không thấy nút tròn = module chưa vào được app đó, báo lại ngay.)
2. Vào màn hình chat / bình luận cần xem cấu trúc, bấm nút tròn mở bảng.
3. Bấm **Dò ngay** trong bảng, chờ vài giây — kết quả quét hiện ngay trong
   ô log của bảng.
4. Bấm **Xuất log** trong bảng, gửi file cho em qua bảng chia sẻ.

Lưu ý: mã Tin nhắn (iMessage) `com.apple.MobileSMS` vẫn là **mã ứng viên**,
chưa xác nhận bằng Filza trên máy anh — nếu iMessage không hiện nút tròn
thì kiểm tra lại mã này trước. Trang Trạng thái module trong Cài đặt có thể
vẫn ghi "chưa từng nạp" do kênh cài đặt bị chặn từ phía app — bảng trong
app mới là nguồn xem chính.

## Ghi log an toàn

Log **không chứa nội dung tin nhắn**: chỉ có tên class, tên hàm, độ dài ký tự
và số đếm. Bản sửa Messenger lưu trong vùng cài đặt của ClownEdit trên máy
(`edits_messenger`), không gửi đi đâu.
