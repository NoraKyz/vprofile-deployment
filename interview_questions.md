# Danh Sách Câu Hỏi Phỏng Vấn DevOps Intern

Chào Quý Long, dưới đây là danh sách câu hỏi phỏng vấn được thiết kế bởi một DevOps Engineer với 10 năm kinh nghiệm, dựa trên hồ sơ năng lực (CV) xuất sắc của bạn (GPA 3.69, nền tảng thuật toán ICPC) và dự án thực tế **vProfile** mà bạn đang triển khai.

Mục tiêu của bộ câu hỏi này không chỉ để kiểm tra lý thuyết, mà còn đánh giá **tư duy hệ thống (system thinking)**, **khả năng tự động hóa** và **kỹ năng giải quyết sự cố (troubleshooting)** của bạn.

---

## PHẦN 1: KIẾN THỨC KỸ NĂNG TRONG CV (22 câu)

### 1. Ảo hóa & Hạ tầng (Virtualization & Vagrant)
1. **Câu 1:** Phân biệt Type 1 Hypervisor và Type 2 Hypervisor. Oracle VirtualBox thuộc loại nào? Tại sao trong môi trường Production thực tế người ta lại không dùng VirtualBox?
2. **Câu 2:** Tệp tin `Vagrantfile` đóng vai trò gì trong quá trình Infrastructure as Code (IaC) mức độ cơ bản? Khi bạn gõ lệnh `vagrant up`, quy trình tương tác giữa Vagrant và VirtualBox diễn ra như thế nào?
3. **Câu 3:** Phân biệt cơ chế mạng **Private Network** và **Public Network** trong cấu hình Vagrant. Làm thế nào để các máy ảo có thể giao tiếp nội bộ với nhau bằng IP tĩnh nhưng vẫn tải được thư viện từ Internet?
4. **Câu 4:** Vagrant Provisioning là gì? Sự khác nhau giữa việc sử dụng Shell Provisioner và Ansible Provisioner trong việc khởi tạo cấu hình ban đầu cho máy ảo?

### 2. Công nghệ Container (Docker & Docker Compose)
5. **Câu 5:** Phân biệt một cách chi tiết sự khác nhau về mặt kiến trúc giữa Máy ảo (VM) và Container. Tại sao Container lại khởi động nhanh hơn và tốn ít tài nguyên hơn VM?
6. **Câu 6:** Trình bày cơ chế **Docker Layer Caching**. Khi viết Dockerfile cho một ứng dụng Java/Maven, tại sao việc đặt lệnh `COPY pom.xml` và `RUN mvn dependency:go-offline` trước lệnh `COPY src` lại giúp tối ưu hóa thời gian build?
7. **Câu 7:** **Multi-stage Build** trong Dockerfile là gì? Lợi ích lớn nhất của nó đối với môi trường Producton của dự án Java là gì? Hãy phân tích dựa trên Dockerfile của dự án vProfile.
8. **Câu 8:** Sự khác biệt giữa hai chỉ thị `CMD` và `ENTRYPOINT` trong Dockerfile là gì? Khi nào ta nên kết hợp cả hai chỉ thị này?
9. **Câu 9:** Docker Compose là gì? Khi nào ta nên sử dụng Docker Compose thay vì viết các lệnh `docker run` đơn lẻ? Làm sao để thiết lập thứ tự khởi chạy giữa các dịch vụ trong Docker Compose?
10. **Câu 10:** Phân biệt **Volume** và **Bind Mount** trong Docker. Khi nào nên dùng loại nào để lưu trữ dữ liệu bền vững (persistent data) cho database?

### 3. Tự động hóa CI/CD (GitLab CI/CD & Jenkins)
11. **Câu 11:** Hãy giải thích kiến trúc hoạt động của GitLab CI/CD. GitLab Runner hoạt động theo cơ chế Push hay Pull từ GitLab Server? Điều này có lợi thế gì về mặt bảo mật mạng?
12. **Câu 12:** Trong tệp cấu hình `.gitlab-ci.yml`, các từ khóa `stages`, `variables`, `before_script`, và `script` có ý nghĩa và vai trò gì?
13. **Câu 13:** Làm thế nào để truyền các thông tin nhạy cảm (như mật khẩu Registry, SSH Private Key) vào pipeline GitLab CI/CD một cách an toàn mà không được phép lưu trữ dưới dạng bản rõ (hardcode) trong mã nguồn?
14. **Câu 14:** Giải thích cơ chế hoạt động của **SSH Key-based Authentication** (Khóa công khai - Public Key và Khóa riêng tư - Private Key). Khi GitLab Runner SSH sang máy chủ khác để deploy, nó cần giữ khóa nào?
15. **Câu 15:** So sánh sự khác nhau về mặt kiến trúc và quản lý node giữa **GitLab Runner** và **Jenkins Agent** (Master-Slave/Controller-Agent).
16. **Câu 16:** Trong Jenkins, "Parameterized Build" là gì? Hãy nêu một tình huống thực tế mà bạn bắt buộc phải dùng tham số (parameter) khi kích hoạt build job.

### 4. Giám sát hệ thống (Monitoring - Zabbix)
17. **Câu 17:** Giải thích nguyên lý hoạt động của Zabbix. Phân biệt cơ chế giám sát **Zabbix Agent Active** và **Zabbix Agent Passive**. Khi nào nên cấu hình Active Mode?
18. **Câu 18:** Trong Zabbix, định nghĩa **Item** và **Trigger** là gì? Làm thế nào để thiết lập một Trigger tự động gửi cảnh báo qua Telegram/Email khi dung lượng RAM của App Server vượt quá 90% liên tục trong 5 phút?
19. **Câu 19:** Zabbix template là gì? Tại sao việc sử dụng template lại quan trọng khi hệ thống mở rộng quy mô từ 2 máy App lên 100 máy App?

### 5. Quản lý mã nguồn (Git & GitHub)
20. **Câu 20:** Git **Fork** là gì và nó khác gì so với Git **Clone**? Quy trình chuẩn để một lập trình viên đóng góp mã nguồn (Pull Request) vào một kho lưu trữ chung thông qua Fork là gì?
21. **Câu 21:** Phân biệt `git merge` và `git rebase`. Khi nào nên dùng rebase thay vì merge để giữ lịch sử commit sạch sẽ?
22. **Câu 22:** Công cụ **Fork Client** (phần mềm GUI) hỗ trợ gì cho bạn trong việc quản lý nhánh, xử lý xung đột (conflict) so với việc sử dụng Git CLI truyền thống?

---

## PHẦN 2: KIẾN THỨC THỰC TẾ DỰ ÁN vPROFILE (22 câu)

### 1. Kiến trúc hệ thống & Mạng (System Architecture & Network)
23. **Câu 23:** Hãy mô tả kiến trúc 3-tier của dự án vProfile. Vai trò cụ thể của Nginx Load Balancer đặt trước cụm Tomcat là gì?
24. **Câu 24:** Tại sao chúng ta cần bộ nhớ đệm Memcached trong hệ thống vProfile? Cơ chế lưu trữ Session tập trung (Session Clustering) thông qua Memcached giải quyết bài toán gì khi Nginx chuyển hướng request của người dùng giữa các node Tomcat?
25. **Câu 25:** RabbitMQ đóng vai trò gì trong dự án này? Hãy đưa ra một ví dụ về tác vụ cụ thể trong ứng dụng vProfile nên được xử lý bất đồng bộ qua RabbitMQ thay vì xử lý trực tiếp trên Tomcat.
26. **Câu 26:** Giải thích cách thiết lập IP tĩnh cho 6 máy ảo trong dự án. Tại sao các máy ảo dùng dải IP `192.168.56.x`? Máy host (Windows) giao tiếp với các máy ảo này qua card mạng nào của VirtualBox?
27. **Câu 27:** Tại sao máy Database (`vprofile-db`), Memcached (`vprofile-mc`), RabbitMQ (`vprofile-rmq`) chỉ nên cấu hình IP nội bộ (Private Network) và chặn hoàn toàn kết nối trực tiếp từ Internet?

### 2. Tự động hóa hạ tầng & Bảo mật (Infrastructure & Security)
28. **Câu 28:** Trong script `setup_app.sh`, bạn thực hiện tạo user deploy phi root là `vprofile` và thêm user này vào group `docker`. Tại sao không dùng user `root` để deploy? Việc thêm user `vprofile` vào group `docker` có tiềm ẩn rủi ro bảo mật nào không (Docker Socket Vulnerability)?
29. **Câu 29:** Phân tích cấu hình tường lửa (UFW) trên máy App Server (`vprofile-app01`). Tại sao ta lại chỉ cho phép kết nối tới cổng `8080` từ địa chỉ IP của Load Balancer (`192.168.56.20`)? Lệnh UFW cụ thể để thực hiện việc này là gì?
30. **Câu 30:** File cơ sở dữ liệu ban đầu `accountsdb.sql` được import vào Database Server như thế nào? Hãy viết câu lệnh thực hiện import dữ liệu từ xa (remote import) từ máy App sang máy Database.
31. **Câu 31:** Tại sao trong dự án này, các dịch vụ trung gian (MySQL, Memcached, RabbitMQ) lại chạy trực tiếp trên hệ điều hành (Native OS Service), còn Tomcat lại chạy trong Docker Container? Lựa chọn kiến trúc này mang lại ưu và nhược điểm gì?

### 3. Quy trình triển khai CI/CD Pipeline
32. **Câu 32:** Trong tệp `.gitlab-ci.yml`, tại sao stage triển khai (`deploy`) lại sử dụng phương thức **Agentless** (Runner trên `dev-server` dùng SSH kết nối sang máy App để chạy container) thay vì cài đặt Runner trực tiếp trên máy App?
33. **Câu 33:** Giải thích ý nghĩa của lệnh `ssh-keyscan` được sử dụng trong job `deploy`. Nếu không chạy lệnh này, pipeline GitLab CI/CD sẽ bị treo hoặc lỗi ở bước nào?
34. **Câu 34:** Phân tích câu lệnh triển khai qua SSH:
    `ssh -o StrictHostKeyChecking=no vprofile@192.168.56.21 "docker rm -f $DOCKER_CONTAINER || true && docker run ..."`
    Tại sao lại phải có cụm từ `|| true` ở sau lệnh xóa container? Nếu bỏ nó đi thì chuyện gì sẽ xảy ra ở lần triển khai đầu tiên?
35. **Câu 35:** Tại sao job `showlog` lại phải lặp lại toàn bộ phần `before_script` liên quan đến việc nạp SSH private key và chạy `ssh-keyscan` giống hệt job `deploy`? Bản chất "Stateless" của các job trong GitLab CI/CD là gì?
36. **Câu 36:** Giải thích cách tối ưu hóa sự lặp lại của phần cấu hình SSH key trong file cấu hình `.gitlab-ci.yml` bằng cách sử dụng **YAML Anchors** (`&ssh_setup` và `*ssh_setup`).
37. **Câu 37:** Làm sao để cấu hình phân quyền để máy Runner (trên `dev-server`) có thể SSH không mật khẩu vào máy App (`vprofile-app01`) dưới quyền user `vprofile`? Giải thích tác dụng của lệnh `ssh-copy-id`.
38. **Câu 38:** Làm thế nào để Docker trên máy App (`vprofile-app01`) có thể tải được image từ Private Registry (`registry.norakyz.site`)? Lệnh xác thực nào được thực thi trước khi pull image?

### 4. Triển khai HA & Xử lý sự cố (High Availability & Troubleshooting)
39. **Câu 39:** Bạn thiết lập tính năng sẵn sàng cao (High Availability - HA) cho dự án vProfile như thế nào? Giải thích cách sử dụng vòng lặp `for` trong shell script của GitLab CI/CD để tự động deploy ứng dụng lên cả 2 máy App Server.
40. **Câu 40:** Khi bạn truy cập website qua Load Balancer và nhận lỗi **502 Bad Gateway** từ Nginx. Hãy trình bày quy trình 3 bước để bạn cô lập và tìm ra chính xác nguyên nhân lỗi (Troubleshooting workflow).
41. **Câu 41:** Trong quá trình chạy pipeline GitLab CI/CD, bạn gặp lỗi: `write (192.168.56.22): No route to host` ở bước `ssh-keyscan`. Lỗi này chỉ ra điều gì và hướng xử lý cụ thể của bạn là gì?
42. **Câu 42:** Khi container ứng dụng Tomcat khởi chạy trên máy App Server, làm thế nào nó biết được địa chỉ IP của Database, Memcached và RabbitMQ để kết nối? Các thông tin kết nối này được cấu hình ở đâu trong mã nguồn dự án vProfile?
43. **Câu 43:** (Nâng cao) Hiện tại cụm Tomcat có 2 máy App. Khi bạn deploy bằng cách xóa container cũ và chạy container mới, dịch vụ sẽ bị gián đoạn trong vài giây (Downtime). Bạn sẽ đề xuất giải pháp/cải tiến gì cho pipeline để đạt được **Zero-downtime Deployment (triển khai không gián đoạn)**?

---

*Lưu ý: Đáp án chi tiết và hướng dẫn trả lời cho từng câu hỏi nằm trong file [interview_answers.md](file:///d:/devopsedu/interview_answers.md).*
