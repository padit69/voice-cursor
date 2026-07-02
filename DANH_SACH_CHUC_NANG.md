# Danh sách chức năng app VoiceCursor

## Tổng quan

VoiceCursor là ứng dụng macOS dạng menu bar giúp chuyển giọng nói thành văn bản và dán kết quả vào ứng dụng đang được focus trước khi bắt đầu ghi âm.

## Chức năng chính

### 1. Ghi âm và nhận diện giọng nói

- Bắt đầu hoặc dừng ghi âm từ menu bar.
- Bắt đầu hoặc dừng ghi âm từ nút microphone nổi trên màn hình.
- Hủy phiên ghi âm hiện tại mà không dán văn bản.
- Hiển thị trạng thái phiên ghi âm: Ready, Starting, Listening, Canceled, đang transcribe hoặc lỗi.
- Hiển thị preview nội dung transcript trong menu bar và trên nút microphone nổi.
- Tự động xử lý transcript cuối cùng sau khi người dùng dừng ghi âm.

### 2. Dán transcript vào ứng dụng đang dùng

- Ghi nhớ ứng dụng được focus trước khi bắt đầu ghi âm.
- Tự động kích hoạt lại ứng dụng đích sau khi transcribe xong.
- Dán transcript bằng clipboard và phím tắt Cmd+V.
- Khôi phục clipboard cũ sau khi dán để tránh mất nội dung người dùng đã copy trước đó.
- Có thể bật hoặc tắt tự động dán transcript sau khi dừng ghi âm.
- Có chế độ Terminal safe paste để làm sạch transcript trước khi dán vào Terminal, iTerm, Warp, VS Code, Cursor, Alacritty, Kitty, Hyper và các app tương tự.

### 3. Menu bar

- Hiển thị icon microphone trên menu bar.
- Icon đổi trạng thái khi đang ghi âm.
- Hiển thị tên app và trạng thái hiện tại.
- Hiển thị preview transcript tối đa 4 dòng.
- Hiển thị provider nhận diện giọng nói đang dùng.
- Hiển thị ngôn ngữ nhận diện hiện tại.
- Có nút Start Voice hoặc Stop Voice.
- Có nút Cancel without pasting khi đang ghi âm.
- Mở cửa sổ Settings.
- Yêu cầu quyền hệ thống cần thiết.
- Thoát ứng dụng.

### 4. Nút microphone nổi

- Hiển thị nút microphone nổi trên tất cả Spaces và fullscreen app.
- Bấm để bắt đầu hoặc dừng ghi âm.
- Khi đang ghi âm, nút đổi sang trạng thái stop màu đỏ.
- Hiển thị nút hủy nhỏ khi đang ghi âm.
- Hiển thị preview transcript ngắn ngay dưới nút nổi.
- Cho phép kéo thả để đổi vị trí nút nổi.
- Lưu và khôi phục vị trí nút nổi bằng UserDefaults.
- Có thể bật hoặc tắt nút nổi trong Settings.

### 5. Cửa sổ Settings

- Giao diện Settings dùng sidebar với các tab:
  - General
  - Providers
  - Permissions
  - About
- Tab General cho phép cấu hình:
  - Ngôn ngữ nhận diện.
  - Hiển thị hoặc ẩn nút microphone nổi.
  - Tự động dán transcript sau khi dừng.
  - Terminal safe paste.
  - Hủy ghi âm hiện tại nếu đang có phiên ghi âm.
- Tab Providers cho phép chọn engine nhận diện giọng nói.
- Tab Permissions hiển thị các quyền bắt buộc và có nút yêu cầu Accessibility Permission.
- Tab About hiển thị tên app, version, bundle identifier và danh sách provider.

### 6. Ngôn ngữ nhận diện

- Hỗ trợ Auto / Mixed.
- Hỗ trợ Vietnamese (vi-VN).
- Hỗ trợ English (en-US).
- Mặc định dùng Vietnamese (vi-VN).
- Với Apple Local, Auto / Mixed hiện fallback sang locale Vietnamese.
- Với OpenAI và Whisper, ngôn ngữ được truyền bằng mã `auto`, `vi` hoặc `en`.

## Provider nhận diện giọng nói

### 1. Apple Local

- Dùng macOS Speech Recognition.
- Nhận diện trực tiếp trên macOS.
- Có partial transcript trong khi đang ghi âm.
- Cần quyền Microphone và Speech Recognition.
- Không cần cấu hình API key hoặc model bên ngoài.

### 2. Whisper Local

- Ghi âm trước, transcribe sau khi người dùng dừng ghi âm.
- Chạy binary tương thích whisper.cpp trên máy local.
- Cho phép chọn đường dẫn whisper binary.
- Cho phép chọn đường dẫn Whisper model.
- Kiểm tra binary có quyền execute.
- Kiểm tra model file tồn tại.
- Xuất transcript từ file `.txt` của whisper.cpp hoặc stdout.

### 3. OpenAI Cloud

- Ghi âm rồi upload audio lên OpenAI audio transcription endpoint.
- Hỗ trợ các model:
  - `gpt-4o-transcribe`
  - `gpt-4o-mini-transcribe`
  - `whisper-1`
- Lưu OpenAI API key trong Keychain.
- Cho phép nhập system prompt để hướng dẫn tên riêng, từ vựng, dấu câu hoặc phong cách transcript.
- Có tùy chọn realtime preview với các model không phải `whisper-1`.
- Khi bật realtime preview, app stream audio qua WebSocket và cập nhật transcript trong lúc ghi âm.
- Khi tắt realtime preview hoặc dùng `whisper-1`, app transcribe sau khi dừng ghi âm.

## Quyền hệ thống

- Microphone: cần cho tất cả provider.
- Speech Recognition: cần cho Apple Local.
- Accessibility: cần để kích hoạt lại app đích và gửi Cmd+V.
- App tự prompt Accessibility khi khởi chạy và khi người dùng bấm Request Permissions.

## Lưu trữ và cấu hình

- Các tùy chọn thông thường lưu bằng UserDefaults.
- OpenAI API key lưu trong macOS Keychain.
- Vị trí nút microphone nổi lưu bằng UserDefaults.
- Các cấu hình được áp dụng lại khi mở app hoặc khi Settings thay đổi.

## Chức năng kỹ thuật và phát hành

- App chạy dưới dạng accessory app, không hiển thị Dock icon chính.
- Có project Xcode cho macOS.
- Có script build kiểm thử local.
- Có script tạo DMG.
- Có script tạo release theo tag.
- Có workflow GitHub Actions cho build, PR check và release.

## Giới hạn hiện tại trong code

- Launch at login đang có toggle trong Settings nhưng bị disable, chưa hoạt động cho bản build hiện tại.
- Các notification `ShowHome`, `ShowSettings`, `ShowAbout` hiện cùng mở cửa sổ Settings.
- Apple Local không hỗ trợ Auto / Mixed thật sự, hiện dùng Vietnamese làm fallback.
- OpenAI Cloud cần API key và kết nối mạng.
- Whisper Local cần người dùng tự cấu hình binary và model hợp lệ.
