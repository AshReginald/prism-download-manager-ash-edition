# Hướng dẫn cài và dùng Prism Ash Edition

Hướng dẫn này dành cho máy dùng Windows 10 hoặc 11 loại 64 bit. Bạn có thể cài và tải tệp bằng các nút trên màn hình.

## 1. Tải và cài Prism

1. Bấm [Tải tệp cài Prism](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/install_prism_ash.cmd) và chờ tải xong.
2. Bấm biểu tượng thư mục màu vàng trên thanh dưới cùng của màn hình. Bên trái, chọn **Tải xuống (Downloads)**. Tìm tệp **install_prism_ash.cmd**. Windows có thể chỉ hiện tên **install_prism_ash**.
3. Bấm đúp **install_prism_ash.cmd**. Tệp tự tải các thành phần cần thiết. Nếu có lỗi, cửa sổ sẽ giữ lại để bạn chụp ảnh gửi người hỗ trợ.
4. Khi cửa sổ chọn thư mục hiện ra, bấm vào nơi bạn muốn đặt Prism, ví dụ **Tài liệu (Documents)**, rồi bấm **OK**. Tệp cài sẽ tạo thư mục **Prism Ash Edition** bên trong chỗ bạn chọn.
5. Đợi một lát để Prism tải và tự mở. Nếu có cửa sổ chào mừng, bấm **Bỏ qua (Skip)** để vào màn hình chính.

Để mở lại sau này, vào thư mục **Prism Ash Edition** ở chỗ bạn đã chọn và bấm đúp vào **start_prism_ash**. Tên đầy đủ của tệp này là **start_prism_ash.cmd**.

**Nếu Windows hiện “Smart App Control blocked an app”** — Bấm **Okay** để đóng thông báo. Windows 11 có thể chặn cả tệp cài và Prism vì bản 1.2.15 chưa được ký số. [Giải thích của Microsoft](https://support.microsoft.com/en-us/windows/security/threat-malware-protection/smart-app-control-frequently-asked-questions)

## 2. Đổi Prism sang tiếng Việt

Nếu Prism đang hiện tiếng Anh, bấm hình bánh răng của Prism để mở **Settings**. Chọn **General**, tìm **Language**, rồi chọn **Tiếng Việt**.

## 3. Tải thử một tệp

1. Mở Prism. Bấm **Thêm URL (Add URL)** ở phía trên cửa sổ. Nút này dùng để nhập địa chỉ của tệp bạn muốn tải.
2. Để tải thử, bôi đen cả dòng địa chỉ bên dưới. Giữ phím **Ctrl** và bấm **C** để sao chép. Sau đó bấm vào ô **Địa chỉ (Address)** trong Prism, giữ **Ctrl** và bấm **V** để dán.

   ```text
   https://raw.githubusercontent.com/AshReginald/prism-download-manager-ash-edition/main/LICENSE
   ```

3. Bấm **Tiếp tục (Continue)**. Khi cửa sổ **Tải tệp (Download file)** hiện ra, xem dòng **Lưu vào (Save to)** để biết tệp sẽ nằm ở đâu. Bạn có thể giữ nguyên nơi đã chọn hoặc bấm **Duyệt… (Browse…)** để chọn chỗ khác.
4. Bấm **Bắt đầu tải xuống (Start download)**. Bạn sẽ thấy một dòng mới trong cửa sổ chính. Chờ dòng đó hiện **Hoàn tất (Completed)**.
5. Bấm chuột phải vào dòng vừa tải, rồi chọn **Hiển thị trong thư mục (Show in folder)**. Windows sẽ mở đúng thư mục và chọn tệp vừa tải.

Để tải tệp khác, bấm chuột phải vào nút hoặc chữ tải tệp trên trang web, chọn **Sao chép địa chỉ liên kết (Copy link address)**, rồi dán vào Prism như ở bước 2.

## 4. Tạm dừng, tải tiếp hoặc tải lại

Trong danh sách của Prism, bấm chuột phải vào tệp cần xử lý.

- Chọn **Tạm dừng (Pause)** để dừng tạm một tệp đang tải.
- Chọn **Tiếp tục (Resume)** để tải tiếp.
- Nếu tải bị lỗi, kiểm tra mạng, rồi chọn **Tiếp tục (Resume)** nếu nút này dùng được. Chọn **Tải lại (Redownload)** nếu bạn muốn tải lại từ đầu.

## 5. Cập nhật hoặc gỡ Prism

- **Cập nhật từ bản 1.2.16 trở đi.** Thoát Prism: bấm chuột phải vào biểu tượng Prism cạnh đồng hồ Windows, chọn **Quit Prism (Thoát)**. Nếu chưa thấy biểu tượng, bấm mũi tên cạnh đồng hồ. Mở thư mục **Prism Ash Edition**, bấm đúp **update_prism_ash.cmd** và đợi Prism tự mở lại. Tệp này tự tải bản mới nhất về đúng chỗ đang dùng. Thư mục **data**, thiết lập, lịch sử và tệp đã tải được giữ lại.
- **Đang dùng bản cũ, chưa có tệp cập nhật.** Thoát Prism như trên. Tải lại [tệp cài mới nhất](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/install_prism_ash.cmd), bấm đúp để mở. Khi được hỏi chỗ cài, chọn **chính thư mục Prism Ash Edition cũ** (bên trong có **prism.exe** và **portable.txt**), bấm **OK**, rồi bấm **Yes (Có)** để cập nhật. Không cần gỡ bản cũ hay chép dữ liệu sang chỗ khác.
- **Gỡ Prism.** Thoát Prism, rồi đưa thư mục **Prism Ash Edition** vào Thùng rác. Nếu có tệp cần giữ, chép chúng ra ngoài trước. Prism để tệp đã tải và thiết lập trong thư mục **data** theo mặc định.

## Dùng bản ZIP

1. Bấm [Tải bản ZIP của Prism](https://github.com/AshReginald/prism-download-manager-ash-edition/releases/latest/download/Prism-Ash-Edition-windows-x64-portable.zip).
2. Bấm chuột phải vào tệp vừa tải, chọn **Giải nén tất cả (Extract All)**, rồi bấm **Giải nén (Extract)**. Bạn có thể giữ nguyên thư mục Windows đề xuất.
3. Mở thư mục vừa giải nén và bấm nhanh hai lần vào **start_prism_ash**. Windows có thể hiện đầy đủ tên là **start_prism_ash.cmd**.

Nếu bản ZIP báo thiếu WebView2, dùng tệp cài ở mục 1. Tệp cài sẽ tự tải thành phần này của Microsoft khi cần.

## Nếu có trục trặc

- **Không tìm thấy tệp cài.** Tìm **install_prism_ash** trong thư mục **Tải xuống (Downloads)** hoặc mở danh sách tệp đã tải của trình duyệt.
- **Bấm Chạy với PowerShell mà không thấy cửa sổ chọn thư mục.** Windows PowerShell có thể đang chặn tệp cài và tự đóng cửa sổ. Nếu máy của bạn cho phép mở Prism, bạn có thể làm theo mục **Dùng bản ZIP** để giải nén trực tiếp. Nếu máy đã báo **Smart App Control** khi mở Prism, cùng bản ZIP đó vẫn có thể bị chặn. [Giải thích của Microsoft về PowerShell](https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_execution_policies?view=powershell-5.1)
- **Đã có thư mục Prism Ash Edition.** Tệp cài mới sẽ hỏi bạn có muốn cập nhật bản đang dùng không. Chọn **Yes (Có)** để giữ dữ liệu và cập nhật tại chỗ. Nếu báo đây không phải thư mục Prism, chọn đúng thư mục có **prism.exe** và **portable.txt**.
- **Prism không tải được tệp từ một trang web.** Thử địa chỉ mẫu ở mục 3. Nếu tệp mẫu tải được, trang bạn muốn tải có thể yêu cầu đăng nhập hoặc nút bạn đã sao chép chỉ dẫn đến một trang xem. Hãy thử tìm nút tải tệp trên trang đó hoặc tải bằng trình duyệt.
- **Bộ cài báo lỗi hoặc Prism không mở.** Nếu hộp thoại ghi **Smart App Control**, xem hướng dẫn ở mục 1. Với lỗi khác, chụp ảnh hộp thoại và cho biết bạn đã bấm đến bước nào. [Nơi báo lỗi Prism Ash Edition](https://github.com/AshReginald/prism-download-manager-ash-edition/issues)
