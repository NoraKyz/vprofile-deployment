# Đáp Án Chi Tiết Bộ Câu Hỏi Phỏng Vấn DevOps Intern

Dưới đây là đáp án chi tiết và hướng dẫn trả lời cho 43 câu hỏi phỏng vấn dành cho Quý Long. Các câu trả lời được thiết kế chuẩn chỉ, kết hợp giữa lý thuyết cốt lõi và kinh nghiệm thực tế triển khai hệ thống **vProfile**.

---

## PHẦN 1: KIẾN THỨC KỸ NĂNG TRONG CV (22 câu)

### 1. Ảo hóa & Hạ tầng (Virtualization & Vagrant)

#### **Câu 1: Phân biệt Type 1 Hypervisor và Type 2 Hypervisor. Oracle VirtualBox thuộc loại nào? Tại sao trong môi trường Production thực tế người ta lại không dùng VirtualBox?**
* **Trả lời:**
  * **Type 1 Hypervisor (Bare-metal):** Cài đặt trực tiếp lên phần cứng vật lý mà không cần hệ điều hành trung gian (Ví dụ: VMware ESXi, Microsoft Hyper-V, KVM). Nó cho hiệu năng tối đa và tính ổn định cao.
  * **Type 2 Hypervisor (Hosted):** Chạy như một ứng dụng phần mềm trên một hệ điều hành máy host sẵn có (Ví dụ: Oracle VirtualBox, VMware Workstation).
  * **VirtualBox** là **Type 2 Hypervisor**.
  * **Lý do không dùng VirtualBox ở Production:**
    * **Hiệu năng kém:** Phải đi qua lớp hệ điều hành host nên tốn tài nguyên và tăng độ trễ (overhead).
    * **Không tối ưu cho HA & Scaling:** Thiếu các tính năng quản lý tài nguyên tập trung nâng cao, clustering, live migration (chuyển máy ảo trực tuyến không downtime) như VMware vSphere hoặc Nutanix.
    * **Quản trị khó khăn:** Không tối ưu cho tự động hóa quy mô lớn và giám sát hạ tầng doanh nghiệp.

#### **Câu 2: Tệp tin `Vagrantfile` đóng vai trò gì trong quá trình Infrastructure as Code (IaC) mức độ cơ bản? Khi bạn gõ lệnh `vagrant up`, quy trình tương tác giữa Vagrant và VirtualBox diễn ra như thế nào?**
* **Trả lời:**
  * **Vai trò:** `Vagrantfile` là tệp cấu hình viết bằng ngôn ngữ Ruby, định nghĩa cấu hình phần cứng (RAM, CPU, Disk), mạng (IP, Port forwarding), và các script cài đặt (provisioner) cho máy ảo. Nó giúp định nghĩa hạ tầng dưới dạng mã nguồn (IaC), cho phép tái sinh môi trường thử nghiệm giống hệt nhau chỉ bằng 1 câu lệnh.
  * **Quy trình khi chạy `vagrant up`:**
    1. Vagrant đọc cấu hình trong `Vagrantfile`.
    2. Vagrant kiểm tra xem máy ảo đã được tạo chưa. Nếu chưa, nó sẽ tìm và tải xuống "Box image" từ Vagrant Cloud về máy local.
    3. Vagrant gọi API của VirtualBox (thông qua CLI `VBoxManage`) để ra lệnh khởi tạo một VM mới từ Box đó, thiết lập RAM, CPU và các card mạng.
    4. VirtualBox khởi chạy VM dưới nền.
    5. Vagrant đợi máy ảo khởi động xong, sau đó thiết lập kết nối SSH vào VM bằng private key mặc định của Vagrant để thực hiện chạy các script provisioning (shell script, Ansible, v.v.).

#### **Câu 3: Phân biệt cơ chế mạng Private Network và Public Network trong cấu hình Vagrant. Làm thế nào để các máy ảo có thể giao tiếp nội bộ với nhau bằng IP tĩnh nhưng vẫn tải được thư viện từ Internet?**
* **Trả lời:**
  * **Private Network (Host-only):** Tạo ra một mạng nội bộ ảo chỉ dành riêng cho các máy ảo kết nối với nhau và kết nối với máy host. Máy ảo có IP tĩnh nội bộ và thế giới bên ngoài không thể truy cập trực tiếp vào các máy ảo này.
  * **Public Network (Bridged):** Máy ảo kết nối trực tiếp vào card mạng vật lý của máy host, nhận IP trực tiếp từ DHCP server của router mạng nhà bạn giống như một thiết bị vật lý độc lập.
  * **Cách cấu hình giao tiếp nội bộ + có Internet:**
    * Trong `Vagrantfile`, cấu hình máy ảo sử dụng **Private Network** với IP tĩnh (ví dụ: `192.168.56.21`) để các VM liên lạc nội bộ ổn định.
    * Mặc định, Vagrant luôn tự động tạo một card mạng thứ nhất là **NAT (Network Address Translation)**. Card NAT này kết nối qua máy host để đi ra ngoài Internet (để tải thư viện Maven, apt update, v.v.) nhưng chặn các kết nối từ ngoài vào. Nhờ sự kết hợp này, máy ảo vừa có mạng đi ra ngoài vừa bảo mật nội bộ.

#### **Câu 4: Vagrant Provisioning là gì? Sự khác nhau giữa việc sử dụng Shell Provisioner và Ansible Provisioner trong việc khởi tạo cấu hình ban đầu cho máy ảo?**
* **Trả lời:**
  * **Vagrant Provisioning:** Là quá trình tự động cài đặt phần mềm, cấu hình dịch vụ, thiết lập hệ thống ngay sau khi máy ảo được khởi tạo thành công bằng lệnh `vagrant up`.
  * **So sánh Shell và Ansible Provisioner:**
    * **Shell Provisioner:** Thực thi các lệnh shell script tuần tự. Rất đơn giản, không cần cài đặt thêm công cụ gì trên máy host. Tuy nhiên, khó quản lý khi kịch bản phức tạp và không hỗ trợ cơ chế **Idempotency** (tính độc lập - chạy lại nhiều lần không làm thay đổi trạng thái nếu hệ thống đã chuẩn).
    * **Ansible Provisioner:** Sử dụng mô hình khai báo (Declarative) qua các playbook YAML. Rất mạnh mẽ, dễ quản lý cấu hình phức tạp, hỗ trợ Idempotency mặc định và phân chia module rõ ràng, nhưng yêu cầu máy host hoặc máy ảo phải cài đặt Ansible.

---

### 2. Công nghệ Container (Docker & Docker Compose)

#### **Câu 5: Phân biệt một cách chi tiết sự khác nhau về mặt kiến trúc giữa Máy ảo (VM) và Container. Tại sao Container lại khởi động nhanh hơn và tốn ít tài nguyên hơn VM?**
* **Trả lời:**
  * **Kiến trúc Máy ảo (VM):** Mỗi VM bao gồm: Ứng dụng + Các thư viện + **Một Hệ điều hành khách hoàn chỉnh (Guest OS)** chạy trên lớp phần cứng ảo hóa được quản lý bởi Hypervisor.
  * **Kiến trúc Container:** Các Container chạy trực tiếp trên hệ điều hành của máy host (Host OS). Chúng **dùng chung nhân (Kernel)** của Host OS. Các container được cách ly với nhau ở mức tiến trình nhờ các tính năng của Linux Kernel là **Namespaces** (cách ly tài nguyên) và **Control Groups - cgroups** (giới hạn tài nguyên).
  * **Tại sao Container nhanh và nhẹ hơn:**
    * Vì Container không chứa hệ điều hành khách (Guest OS), dung lượng của nó chỉ từ vài MB đến vài trăm MB (so với VM hàng chục GB).
    * Khi khởi động, Container chỉ khởi chạy tiến trình ứng dụng (App Process) trực tiếp trên nhân máy host (mất vài mili-giây), trong khi VM phải trải qua toàn bộ quy trình boot OS, nạp driver, khởi động các service của OS (mất vài chục giây đến vài phút).

#### **Câu 6: Trình bày cơ chế Docker Layer Caching. Khi viết Dockerfile cho một ứng dụng Java/Maven, tại sao việc đặt lệnh `COPY pom.xml` và `RUN mvn dependency:go-offline` trước lệnh `COPY src` lại giúp tối ưu hóa thời gian build?**
* **Trả lời:**
  * **Cơ chế Docker Layer Caching:** Mỗi dòng lệnh trong Dockerfile (như `RUN`, `COPY`, `ADD`) khi thực thi sẽ tạo ra một lớp (layer) ảnh trung gian và được lưu cache lại. Khi build lại ảnh, Docker sẽ quét từ trên xuống: nếu dòng lệnh và các file liên quan không có thay đổi, Docker sẽ dùng lại cache (`Using cache`) mà không chạy lại lệnh đó. Nhưng nếu một layer bị mất cache (do file thay đổi), **tất cả các layer bên dưới nó đều sẽ bị mất cache theo** và bắt buộc phải chạy lại.
  * **Lý do viết tối ưu cho Maven:**
    * Các thư viện dependencies trong `pom.xml` rất ít khi thay đổi, trong khi code trong `src` thay đổi liên tục mỗi lần dev sửa lỗi.
    * Bằng cách chạy `COPY pom.xml .` và `RUN mvn dependency:go-offline` trước, ta tạo ra một layer chứa toàn bộ dependencies đã tải về từ internet. Layer này sẽ được cache lại.
    * Khi sửa code trong `src`, chỉ có bước `COPY src ./src` và lệnh build phía sau bị mất cache. Maven sẽ biên dịch code mới cực nhanh nhờ tận dụng bộ dependencies đã được cache ở layer trước đó mà không phải tải lại hàng trăm MB từ internet.

#### **Câu 7: Multi-stage Build trong Dockerfile là gì? Lợi ích lớn nhất của nó đối với môi trường Production của dự án Java là gì? Hãy phân tích dựa trên Dockerfile của dự án vProfile.**
* **Trả lời:**
  * **Multi-stage Build:** Là kỹ thuật sử dụng nhiều câu lệnh `FROM` trong cùng một Dockerfile. Mỗi stage có thể sử dụng một base image khác nhau. Ta có thể copy các thành phẩm (artifacts) từ stage trước sang stage sau.
  * **Lợi ích lớn nhất:**
    * Giảm tối đa kích thước của Production Image bằng cách loại bỏ các công cụ build nặng nề (như Maven, JDK đầy đủ, mã nguồn gốc) khỏi image cuối cùng, chỉ giữ lại JRE và file `.war/.jar` để chạy.
    * Tăng tính bảo mật vì image cuối cùng không chứa mã nguồn gốc và các công cụ phát triển (nếu hacker hack vào container cũng khó dịch ngược code hoặc khai thác công cụ biên dịch).
  * **Phân tích với vProfile:**
    * **Stage 1 (builder):** Dùng image `maven:3.9-amazoncorretto-17-alpine` để tải dependencies và đóng gói code thành tệp `vprofile-v2.war`.
    * **Stage 2 (deploy):** Dùng image nhẹ hơn `amazoncorretto:17-alpine-jdk`, chỉ cài Tomcat, và chạy lệnh `COPY --from=builder /app/target/vprofile-v2.war ...` để lấy file WAR sang. Image cuối cùng cực kỳ nhỏ gọn và sạch sẽ.

#### **Câu 8: Sự khác biệt giữa hai chỉ thị `CMD` và `ENTRYPOINT` trong Dockerfile là gì? Khi nào ta nên kết hợp cả hai chỉ thị này?**
* **Trả lời:**
  * **ENTRYPOINT:** Thiết lập tiến trình chính (mặc định) sẽ chạy khi container khởi động. Rất khó bị ghi đè khi ta chạy lệnh `docker run`.
  * **CMD:** Định nghĩa các tham số mặc định truyền vào cho `ENTRYPOINT`. Nếu không có `ENTRYPOINT`, `CMD` đóng vai trò là lệnh mặc định. Lệnh `CMD` rất dễ dàng bị ghi đè hoàn toàn nếu ta truyền tham số ở cuối lệnh `docker run`.
  * **Khi kết hợp cả hai:** Ta dùng `ENTRYPOINT` để khai báo tệp thực thi chính, và dùng `CMD` để khai báo các cờ/tham số mặc định.
    * Ví dụ:
      ```dockerfile
      ENTRYPOINT ["ping"]
      CMD ["localhost"]
      ```
      Khi chạy `docker run my-image`, nó sẽ chạy `ping localhost`. Nếu chạy `docker run my-image 8.8.8.8`, nó sẽ chạy `ping 8.8.8.8` (tham số `8.8.8.8` ghi đè lên `CMD` nhưng giữ nguyên `ENTRYPOINT`).

#### **Câu 9: Docker Compose là gì? Khi nào ta nên sử dụng Docker Compose thay vì viết các lệnh `docker run` đơn lẻ? Làm sao để thiết lập thứ tự khởi chạy giữa các dịch vụ trong Docker Compose?**
* **Trả lời:**
  * **Docker Compose:** Là công cụ giúp định nghĩa và quản lý đa container (multi-container) chạy chung trong một ứng dụng thông qua một tệp cấu hình YAML duy nhất (`docker-compose.yml`).
  * **Khi nào nên dùng:** Khi ứng dụng gồm nhiều dịch vụ liên kết với nhau (ví dụ: Tomcat cần kết nối với MySQL và Memcached). Việc dùng compose giúp khởi chạy toàn bộ hệ thống bằng 1 lệnh duy nhất (`docker compose up -d`), tự động tạo mạng nội bộ chung (default network) để các container tự phân giải tên miền của nhau.
  * **Thiết lập thứ tự khởi chạy:** Sử dụng thuộc tính `depends_on` để khai báo độ phụ thuộc.
    * Để chắc chắn container database đã **sẵn sàng nhận kết nối** (chứ không chỉ là container đã khởi động), ta cần kết hợp `depends_on` với cơ chế kiểm tra trạng thái sức khỏe `healthcheck`:
      ```yaml
      services:
        web:
          image: my-web-app
          depends_on:
            db:
              condition: service_healthy
      ```

#### **Câu 10: Phân biệt Volume và Bind Mount trong Docker. Khi nào nên dùng loại nào để lưu trữ dữ liệu bền vững (persistent data) cho database?**
* **Trả lời:**
  * **Bind Mount:** Ánh xạ trực tiếp một đường dẫn cụ thể trên máy host vào trong container (Ví dụ: `/data/mysql` ánh xạ vào `/var/lib/mysql`). Nó phụ thuộc vào cấu trúc thư mục của máy host và không được quản lý bởi Docker.
  * **Volume:** Được tạo và quản lý hoàn toàn bởi Docker, lưu trữ tại một thư mục đặc thù do Docker quản lý (trên Linux mặc định là `/var/lib/docker/volumes/`). Nó an toàn hơn, không phụ thuộc vào hệ điều hành host, dễ dàng sao lưu (backup) và chia sẻ giữa các container.
  * **Lựa chọn cho Database:** **Volume** là lựa chọn được khuyên dùng nhất cho các dữ liệu quan trọng như Database vì tính bảo mật cao, được Docker quản lý hiệu quả và có hiệu năng I/O tốt trên cả các môi trường ảo hóa.

---

### 3. Tự động hóa CI/CD (GitLab CI/CD & Jenkins)

#### **Câu 11: Hãy giải thích kiến trúc hoạt động của GitLab CI/CD. GitLab Runner hoạt động theo cơ chế Push hay Pull từ GitLab Server? Điều này có lợi thế gì về mặt bảo mật mạng?**
* **Trả lời:**
  * **Kiến trúc:** GitLab CI/CD gồm 2 thành phần chính: **GitLab Server** (quản lý giao diện, lưu trữ mã nguồn, điều phối pipeline) và **GitLab Runner** (máy chủ thực thi các câu lệnh thực tế được định nghĩa trong `.gitlab-ci.yml`).
  * **Cơ chế hoạt động:** GitLab Runner hoạt động theo cơ chế **Pull (Inbound)** thông qua Long Polling. Runner sẽ liên tục gửi các request HTTPS (Outbound qua cổng 443) lên GitLab Server để hỏi xem có job nào cần chạy hay không.
  * **Lợi thế bảo mật:**
    * Bạn không cần mở bất kỳ cổng kết nối Inbound nào trên máy Runner từ Internet vào (đóng hoàn toàn cổng SSH/22 hoặc cổng HTTP từ ngoài vào).
    * Giúp bảo vệ hệ thống mạng nội bộ của doanh nghiệp khỏi bị quét cổng. Tường lửa chỉ cần cho phép máy Runner tạo kết nối đi ra ngoài (Outbound) tới GitLab Server.

#### **Câu 12: Trong tệp cấu hình `.gitlab-ci.yml`, các từ khóa `stages`, `variables`, `before_script`, và `script` có ý nghĩa và vai trò gì?**
* **Trả lời:**
  * **`stages`:** Định nghĩa danh sách và thứ tự các giai đoạn của pipeline (Ví dụ: `build` chạy trước, thành công mới chạy `deploy`).
  * **`variables`:** Khai báo các biến môi trường được dùng chung hoặc dùng riêng trong các job để tránh ghi cứng cấu hình.
  * **`before_script`:** Chứa danh sách các câu lệnh chuẩn bị sẽ chạy trước khi thực thi khối `script` chính của job.
  * **`script`:** Phần bắt buộc của mỗi job, chứa các câu lệnh shell thực tế để thực hiện nhiệm vụ của job đó (như chạy test, build image, ssh deploy).

#### **Câu 13: Làm thế nào để truyền các thông tin nhạy cảm (như mật khẩu Registry, SSH Private Key) vào pipeline GitLab CI/CD một cách an toàn mà không được phép lưu trữ dưới dạng bản rõ (hardcode) trong mã nguồn?**
* **Trả lời:**
  * Sử dụng tính năng **GitLab CI/CD Variables** (truy cập vào *Settings > CI/CD > Variables* trên giao diện GitLab).
  * Các biến này sẽ được nạp an toàn vào môi trường chạy của Runner dưới dạng biến môi trường trong lúc thực thi job.
  * **Các tính năng bảo vệ đi kèm:**
    * **Masked:** Ẩn giá trị của biến trong log của job (nếu vô tình echo biến ra log sẽ chỉ hiện dấu `*****`).
    * **Protected:** Chỉ nạp biến này vào pipeline chạy trên các nhánh hoặc thẻ (tag) đã được bảo vệ (tránh việc lập trình viên tự tạo nhánh rác để in trộm key).

#### **Câu 14: Giải thích cơ chế hoạt động của SSH Key-based Authentication (Khóa công khai - Public Key và Khóa riêng tư - Private Key). Khi GitLab Runner SSH sang máy chủ khác để deploy, nó cần giữ khóa nào?**
* **Trả lời:**
  * **Cơ chế:** Dựa trên thuật toán mã hóa bất đối xứng. 
    * **Private Key (Khóa riêng tư):** Giống như "Chìa khóa", phải giữ bí mật tuyệt đối ở phía máy khách muốn kết nối (Client).
    * **Public Key (Khóa công khai):** Giống như "Ổ khóa", được cài đặt sẵn trên máy chủ đích (Server) tại tệp `authorized_keys`.
    * Khi kết nối, Client dùng Private Key để ký một thông điệp thách thức từ Server gửi về. Server dùng Public Key giải mã để xác thực chữ ký. Nếu khớp, kết nối được thiết lập mà không cần nhập mật khẩu.
  * **Khi Runner SSH sang máy App:** GitLab Runner đóng vai trò là Client, nên nó cần nắm giữ **Khóa riêng tư (Private Key)**. Khóa này được đưa vào biến bí mật của GitLab và nạp vào bộ nhớ tạm thời của Runner khi chạy job deploy.

#### **Câu 15: So sánh sự khác nhau về mặt kiến trúc và quản lý node giữa GitLab Runner và Jenkins Agent (Master-Slave/Controller-Agent).**
* **Trả lời:**
  * **GitLab Runner:** Hoạt động cực kỳ độc lập và nhẹ (Stateless). Runner chỉ giao tiếp với GitLab Server qua API HTTPS. Nó không lưu trữ trạng thái lâu dài giữa các job. Cấu hình pipeline nằm hoàn toàn trong mã nguồn (`.gitlab-ci.yml`), rất dễ quản lý phiên bản (GitOps).
  * **Jenkins Agent:** Thường được quản lý tập trung và chặt chẽ bởi Jenkins Controller (Master). Controller kết nối và duy trì kết nối liên tục với Agent (qua SSH hoặc JNLP). Cấu hình của job thường được lưu trên Jenkins Controller chứ không nằm hoàn toàn dưới code (trừ khi dùng Jenkinsfile). Jenkins Agent thường lưu trữ trạng thái (stateful), giữ lại thư mục workspace giữa các lần build để tối ưu tốc độ, nhưng dễ bị lỗi file rác.

#### **Câu 16: Trong Jenkins, "Parameterized Build" là gì? Hãy nêu một tình huống thực tế mà bạn bắt buộc phải dùng tham số (parameter) khi kích hoạt build job.**
* **Trả lời:**
  * **Định nghĩa:** Là tính năng cho phép người dùng nhập vào các tham số (như chuỗi ký tự, lựa chọn, file, v.v.) từ giao diện web trước khi kích hoạt chạy build job.
  * **Tình huống thực tế:** Khi triển khai ứng dụng lên các môi trường khác nhau. Ví dụ: Bạn cấu hình một Choice Parameter đặt tên là `ENVIRONMENT` có các giá trị: `Staging`, `UAT`, `Production`. Khi nhấn Build, người vận hành sẽ chọn môi trường muốn deploy. Script của job sẽ dựa vào biến `$ENVIRONMENT` này để quyết định đẩy code sang cụm máy chủ tương ứng.

---

### 4. Giám sát hệ thống (Monitoring - Zabbix)

#### **Câu 17: Giải thích nguyên lý hoạt động của Zabbix. Phân biệt cơ chế giám sát Zabbix Agent Active và Zabbix Agent Passive. Khi nào nên cấu hình Active Mode?**
* **Trả lời:**
  * **Nguyên lý:** Zabbix sử dụng kiến trúc Server-Client. Zabbix Server thu thập dữ liệu giám sát từ các nguồn (Agent, SNMP, JMX), phân tích dữ liệu dựa trên các Trigger để phát hiện sự cố, lưu dữ liệu vào Database và hiển thị lên giao diện Web.
  * **Phân biệt Active và Passive Mode:**
    * **Passive Mode (Mặc định):** Zabbix Server chủ động kết nối tới cổng 10050 của Zabbix Agent trên máy chủ để yêu cầu gửi dữ liệu metric (Server hỏi - Agent trả lời).
    * **Active Mode:** Zabbix Agent chủ động kết nối tới cổng 10051 của Zabbix Server để tải danh sách các metric cần giám sát, tự thu thập dữ liệu và chủ động gửi về cho Server (Agent tự gửi).
  * **Khi nào dùng Active Mode:**
    * Khi máy chủ giám sát nằm sau tường lửa (chặn toàn bộ kết nối Inbound từ Zabbix Server vào máy chủ).
    * Khi Zabbix Server phải giám sát hàng ngàn máy chủ, việc dùng Active mode giúp giảm tải cực kỳ lớn cho CPU và Network của Zabbix Server (vì Server không cần duy trì kết nối và đi hỏi từng Agent nữa).

#### **Câu 18: Trong Zabbix, định nghĩa Item và Trigger là gì? Làm thế nào để thiết lập một Trigger tự động gửi cảnh báo qua Telegram/Email khi dung lượng RAM của App Server vượt quá 90% liên tục trong 5 phút?**
* **Trả lời:**
  * **Item:** Là phần tử định nghĩa metric cụ thể cần thu thập dữ liệu từ máy chủ (Ví dụ: dung lượng RAM trống, dung lượng đĩa cứng, CPU load).
  * **Trigger:** Là biểu thức logic định nghĩa ngưỡng điều kiện để đánh giá trạng thái của Item (Ví dụ: nếu Item RAM trống < 10% thì Trigger chuyển sang trạng thái PROBLEM).
  * **Thiết lập cảnh báo RAM > 90% trong 5 phút:**
    1. Sử dụng Item có key là `vm.memory.size[pavailable]` (phần trăm RAM còn trống).
    2. Tạo một Trigger với biểu thức (Expression) sử dụng hàm `max()` hoặc `avg()` trong vòng 5 phút (300 giây):
       `last(/App_Server_Template/vm.memory.size[pavailable],#5) < 10` hoặc `max(/App_Server/vm.memory.size[pavailable],5m) < 10` ( RAM còn lại nhỏ hơn 10% liên tục trong 5 phút).
    3. Cấu hình **Action** trong Zabbix: Khi Trigger này chuyển sang `PROBLEM`, hệ thống sẽ kích hoạt một Media Type (định nghĩa script gửi tin nhắn Telegram thông qua Telegram Bot API hoặc SMTP Email) để gửi thông báo tới quản trị viên.

#### **Câu 19: Zabbix template là gì? Tại sao việc sử dụng template lại quan trọng khi hệ thống mở rộng quy mô từ 2 máy App lên 100 máy App?**
* **Trả lời:**
  * **Template:** Là một nhóm các cấu hình giám sát được định nghĩa sẵn (gồm nhiều Items, Triggers, Graphs, Screens) có thể áp dụng chung cho nhiều máy chủ (Hosts).
  * **Tầm quan trọng khi scale hệ thống:**
    * Giúp chuẩn hóa quy trình giám sát. Tất cả 100 máy App sẽ được giám sát các thông số giống hệt nhau mà không cần cấu hình thủ công cho từng máy.
    * Khi cần thay đổi ngưỡng cảnh báo (ví dụ: đổi cảnh báo CPU từ 90% xuống 85%), bạn chỉ cần sửa duy nhất 1 lần trên Template, cấu hình của cả 100 máy chủ sẽ tự động cập nhật ngay lập tức.

---

### 5. Quản lý mã nguồn (Git & GitHub)

#### **Câu 20: Git Fork là gì và nó khác gì so với Git Clone? Quy trình chuẩn để một lập trình viên đóng góp mã nguồn (Pull Request) vào một kho lưu trữ chung thông qua Fork là gì?**
* **Trả lời:**
  * **Fork:** Là hành động nhân bản một kho chứa (repository) của người khác thành một kho chứa riêng nằm trong tài khoản GitHub của bạn trên môi trường cloud. Bạn có toàn quyền ghi/đọc trên kho chứa Fork này.
  * **Clone:** Là hành động tải mã nguồn từ một kho chứa trên mạng (GitHub/GitLab) về ổ đĩa máy tính cá nhân (local) của bạn.
  * **Quy trình đóng góp Pull Request qua Fork:**
    1. Nhấn nút **Fork** dự án gốc (Upstream) về tài khoản cá nhân (Origin).
    2. **Clone** kho chứa Fork (Origin) từ tài khoản cá nhân về máy local.
    3. Tạo một nhánh mới (feature branch) trên máy local để làm việc.
    4. Code, commit và push nhánh mới này lên kho chứa Fork (Origin) của bạn trên GitHub.
    5. Trên giao diện GitHub của kho chứa Fork, nhấn nút **Compare & Pull Request** để gửi yêu cầu gộp mã nguồn từ nhánh của bạn vào nhánh chính của dự án gốc (Upstream).

#### **Câu 21: Phân biệt `git merge` và `git rebase`. Khi nào nên dùng rebase thay vì merge để giữ lịch sử commit sạch sẽ?**
* **Trả lời:**
  * **`git merge`:** Gộp nhánh nguồn vào nhánh đích bằng cách tạo ra một commit gộp mới (Merge Commit). Nó giữ nguyên toàn bộ lịch sử và thời gian của các commit ở cả hai nhánh, nhưng làm biểu đồ nhánh (git graph) trở nên ngoằn ngoèo và nhiều nhánh đan xen.
  * **`git rebase`:** Lấy các commit mới của nhánh hiện tại, tạm thời cất đi, cập nhật gốc (base) của nhánh hiện tại theo commit mới nhất của nhánh nguồn, sau đó áp lại các commit đã cất vào vị trí mới. Nó viết lại lịch sử commit để tạo ra một đường thẳng tắp, không sinh ra Merge Commit thừa.
  * **Khi nào nên dùng rebase:** Nên dùng rebase trên **nhánh local cá nhân** của bạn trước khi gộp vào nhánh chính của nhóm (như `main` hoặc `develop`) để đảm bảo nhánh của bạn luôn đi tiếp từ code mới nhất và lịch sử commit thẳng thắn, sạch sẽ.
  * *Chú ý: Không bao giờ được rebase trên các nhánh dùng chung đã được push lên remote vì nó viết lại lịch sử và sẽ gây lỗi nghiêm trọng cho các thành viên khác.*

#### **Câu 22: Công cụ Fork Client (phần mềm GUI) hỗ trợ gì cho bạn trong việc quản lý nhánh, xử lý xung đột (conflict) so với việc sử dụng Git CLI truyền thống?**
* **Trả lời:**
  * Fork Client cung cấp giao diện trực quan hóa sơ đồ các nhánh (branch graph) rất sinh động, giúp dev dễ nhìn thấy dòng chảy của mã nguồn.
  * **Xử lý conflict:** Khi merge bị conflict, Fork cung cấp công cụ trực quan (Merge Tool side-by-side) giúp so sánh trực tiếp dòng code thay đổi giữa nhánh nguồn (Source), nhánh đích (Target) và kết quả gộp (Result) để dev click chọn dòng muốn giữ lại một cách nhanh chóng, chính xác, hạn chế tối đa việc xóa nhầm code so với việc tìm kiếm các ký tự `<<<<<<<` và `>>>>>>>` bằng CLI.

---

## PHẦN 2: KIẾN THỨC THỰC TẾ DỰ ÁN vPROFILE (22 câu)

### 1. Kiến trúc hệ thống & Mạng (System Architecture & Network)

#### **Câu 23: Hãy mô tả kiến trúc 3-tier của dự án vProfile. Vai trò cụ thể của Nginx Load Balancer đặt trước cụm Tomcat là gì?**
* **Trả lời:**
  * **Kiến trúc 3-tier của vProfile:**
    * **Presentation Tier (Tầng hiển thị):** Nginx Load Balancer tiếp nhận các request HTTP từ client.
    * **Application Tier (Tầng logic):** Cụm máy chủ Apache Tomcat chạy ứng dụng Java Spring MVC dưới dạng Docker container.
    * **Data Tier (Tầng dữ liệu):** Gồm Database MySQL, Caching Memcached và Message Broker RabbitMQ chạy native.
  * **Vai trò của Nginx Load Balancer:**
    * Phân phối tải (Load Balancing) đều các yêu cầu từ người dùng đến 2 node Tomcat (`vprofile-app01` và `vprofile-app02`) để tránh quá tải cho một node đơn lẻ.
    * Đóng vai trò làm **Reverse Proxy** để che giấu IP thật của các máy chủ ứng dụng phía sau, tăng tính bảo mật.
    * Đảm bảo tính sẵn sàng cao (HA): Nếu node `vprofile-app01` bị sập, Nginx tự động phát hiện và chuyển hướng toàn bộ lưu lượng sang node `vprofile-app02`.

#### **Câu 24: Tại sao chúng ta cần bộ nhớ đệm Memcached trong hệ thống vProfile? Cơ chế lưu trữ Session tập trung (Session Clustering) thông qua Memcached giải quyết bài toán gì khi Nginx chuyển hướng request của người dùng giữa các node Tomcat?**
* **Trả lời:**
  * **Lý do cần Memcached:** Dùng làm bộ nhớ đệm (caching) để lưu kết quả các truy vấn database phức tạp, giúp tăng tốc độ phản hồi ứng dụng và giảm tải cho MySQL Database.
  * **Giải quyết bài toán Session:**
    * Trong hệ thống phân tán đa node Tomcat, nếu người dùng đăng nhập vào máy `app01`, thông tin session đăng nhập mặc định sẽ lưu ở bộ nhớ của `app01`. 
    * Khi họ click chức năng tiếp theo, Nginx có thể chuyển hướng request của họ sang máy `app02`. Nếu không có cơ chế đồng bộ, máy `app02` không biết thông tin đăng nhập này và bắt người dùng đăng nhập lại, gây trải nghiệm rất tệ.
    * **Memcached giải quyết bằng cách:** Làm kho lưu trữ Session tập trung. Cả 2 node Tomcat đều ghi và đọc dữ liệu Session của người dùng chung một nơi tại máy `vprofile-mc` (`192.168.56.24`). Nhờ đó, người dùng giữ nguyên trạng thái đăng nhập dù request bị chuyển hướng qua lại giữa các node Tomcat.

#### **Câu 25: RabbitMQ đóng vai trò gì trong dự án này? Hãy đưa ra một ví dụ về tác vụ cụ thể trong ứng dụng vProfile nên được xử lý bất đồng bộ qua RabbitMQ thay vì xử lý trực tiếp trên Tomcat.**
* **Trả lời:**
  * **Vai trò:** RabbitMQ đóng vai trò là **Message Broker (Bộ trung chuyển tin nhắn)**, giúp tách biệt các tác vụ tốn thời gian ra khỏi luồng xử lý chính của Tomcat (Asynchronous Processing).
  * **Ví dụ thực tế:** Tác vụ gửi email xác nhận đăng ký tài khoản cho người dùng mới.
    * Nếu xử lý đồng bộ: Tomcat phải kết nối tới SMTP server, đợi email gửi đi thành công (mất 2-5 giây) rồi mới trả phản hồi về cho người dùng. Người dùng phải đợi trình duyệt load rất lâu.
    * Nếu xử lý bất đồng bộ qua RabbitMQ: Khi người dùng nhấn đăng ký, Tomcat chỉ cần tạo một tin nhắn chứa thông tin email cần gửi, đẩy nhanh tin nhắn này vào hàng đợi của RabbitMQ (mất vài mili-giây) rồi báo ngay cho người dùng "Đăng ký thành công". Một dịch vụ chạy nền (Worker) ở phía sau sẽ tự động đọc tin nhắn từ RabbitMQ và gửi email đi mà không làm ảnh hưởng đến trải nghiệm người dùng.

#### **Câu 26: Giải thích cách thiết lập IP tĩnh cho 6 máy ảo trong dự án. Tại sao các máy ảo dùng dải IP `192.168.56.x`? Máy host (Windows) giao tiếp với các máy ảo này qua card mạng nào của VirtualBox?**
* **Trả lời:**
  * **Cách thiết lập:** Trong `Vagrantfile`, mỗi VM được khai báo cấu hình private network kèm địa chỉ IP tĩnh cụ thể (ví dụ: `app1.vm.network "private_network", ip: "192.168.56.21"`).
  * **Dải IP `192.168.56.x`:** Đây là dải IP mặc định được cấp phát bởi card mạng ảo **VirtualBox Host-Only Network** (thường là card `VirtualBox Host-Only Ethernet Adapter` trên máy host Windows).
  * **Cơ chế giao tiếp:** Máy host Windows giao tiếp với các máy ảo thông qua card mạng ảo Host-Only này. Card này hoạt động giống như một chiếc switch ảo kết nối máy host Windows và 6 máy ảo vào chung một mạng LAN nội bộ riêng biệt.

#### **Câu 27: Tại sao máy Database (`vprofile-db`), Memcached (`vprofile-mc`), RabbitMQ (`vprofile-rmq`) chỉ nên cấu hình IP nội bộ (Private Network) và chặn hoàn toàn kết nối trực tiếp từ Internet?**
* **Trả lời:**
  * **Để bảo mật tối đa hạ tầng dữ liệu:** Các máy database và middleware chứa thông tin cực kỳ quan trọng và nhạy cảm. Chúng chỉ cần giao tiếp với các máy chủ ứng dụng Tomcat để truy xuất dữ liệu.
  * Nếu mở IP public hoặc cho phép kết nối từ internet, tin tặc có thể quét cổng và thực hiện các cuộc tấn công khai thác lỗ hổng trực tiếp vào MySQL, Memcached hay RabbitMQ. 
  * Do đó, chúng được đưa vào mạng Private Network nội bộ, chỉ chấp nhận kết nối từ các IP cụ thể của máy App Server (`192.168.56.21` và `22`) và chặn toàn bộ các IP khác.

---

### 2. Tự động hóa hạ tầng & Bảo mật (Infrastructure & Security)

#### **Câu 28: Trong script `setup_app.sh`, bạn thực hiện tạo user deploy phi root là `vprofile` và thêm user này vào group `docker`. Tại sao không dùng user `root` để deploy? Việc thêm user `vprofile` vào group `docker` có tiềm ẩn rủi ro bảo mật nào không (Docker Socket Vulnerability)?**
* **Trả lời:**
  * **Tại sao không dùng root:** Nguyên tắc đặc quyền tối thiểu (Principle of Least Privilege). Việc hạn chế dùng root giúp giảm thiểu rủi ro khi script deploy bị lỗi hoặc bị chèn mã độc phá hoại toàn bộ hệ thống.
  * **Rủi ro khi thêm vào group `docker` (Docker Socket Vulnerability):**
    * Có rủi ro rất lớn. Mặc dù `vprofile` là user thường, nhưng khi thuộc group `docker`, user này có quyền giao tiếp trực tiếp với Docker Daemon qua socket `/var/run/docker.sock`.
    * Docker Daemon chạy dưới quyền `root`. Một người dùng thuộc nhóm `docker` có thể dễ dàng chạy một container và ánh xạ thư mục gốc `/` của máy host vào container đó (ví dụ: `docker run -v /:/host -it alpine`). Từ đó, họ có toàn quyền đọc, ghi, sửa đổi tất cả các file hệ thống của máy host dưới tư cách là root, dẫn đến leo thang đặc quyền (Privilege Escalation) lên quyền root của máy host.

#### **Câu 29: Phân tích cấu hình tường lửa (UFW) trên máy App Server (`vprofile-app01`). Tại sao ta lại chỉ cho phép kết nối tới cổng `8080` từ địa chỉ IP của Load Balancer (`192.168.56.20`)? Lệnh UFW cụ thể để thực hiện việc này là gì?**
* **Trả lời:**
  * **Tại sao chỉ cho phép Load Balancer kết nối cổng 8080:** Để đảm bảo tất cả lưu lượng truy cập từ người dùng bắt buộc phải đi qua lớp kiểm soát, cân bằng tải và bảo mật của Nginx Load Balancer. Không ai được phép đi đường tắt truy cập trực tiếp vào Tomcat ở cổng 8080.
  * **Lệnh UFW cụ thể:**
    ```bash
    sudo ufw allow proto tcp from 192.168.56.20 to any port 8080
    ```

#### **Câu 30: File cơ sở dữ liệu ban đầu `accountsdb.sql` được import vào Database Server như thế nào? Hãy viết câu lệnh thực hiện import dữ liệu từ xa (remote import) từ máy App sang máy Database.**
* **Trả lời:**
  * **Cách thực hiện:** Database server MySQL (`vprofile-db` - `192.168.56.23`) phải cấu hình cho phép kết nối từ xa (bind-address = `0.0.0.0`) và cấp quyền cho tài khoản `vprofile` truy cập từ IP của máy App. Sau đó, ta đứng từ máy App chạy lệnh client mysql để import dữ liệu.
  * **Câu lệnh remote import:**
    ```bash
    mysql -h 192.168.56.23 -u vprofile -padmin123 vprofile < /datas/vprofile/accountsdb.sql
    ```

#### **Câu 31: Tại sao trong dự án này, các dịch vụ trung gian (MySQL, Memcached, RabbitMQ) lại chạy trực tiếp trên hệ điều hành (Native OS Service), còn Tomcat lại chạy trong Docker Container? Lựa chọn kiến trúc này mang lại ưu và nhược điểm gì?**
* **Trả lời:**
  * **Ưu điểm:**
    * **Hiệu năng I/O tốt nhất cho Database:** Database chạy native sẽ tận dụng tối đa tốc độ đọc/ghi ổ đĩa cứng và ram vật lý mà không bị suy hao qua lớp ảo hóa mạng/ổ đĩa của Docker.
    * **Ứng dụng dễ đóng gói, dễ scale:** Tomcat chứa code ứng dụng (thay đổi liên tục), việc đưa vào Docker giúp đóng gói ứng dụng gọn gàng, dễ dàng nhân bản ra nhiều máy App chỉ bằng lệnh pull/run image.
  * **Nhược điểm:**
    * **Khó quản lý và backup hạ tầng:** Các dịch vụ Native đòi hỏi phải viết các script cài đặt phức tạp theo hệ điều hành (như apt install, cấu hình cấu trúc thư mục thủ công trên OS), khó di chuyển sang OS khác so với việc chỉ cần chạy file docker-compose.

---

### 3. Quy trình triển khai CI/CD Pipeline

#### **Câu 32: Trong tệp `.gitlab-ci.yml`, tại sao stage triển khai (`deploy`) lại sử dụng phương thức Agentless (Runner trên `dev-server` dùng SSH kết nối sang máy App để chạy container) thay vì cài đặt Runner trực tiếp trên máy App?**
* **Trả lời:**
  * **Ưu điểm bảo mật và tài nguyên:**
    * Giúp bảo vệ các máy App Server khỏi phải cài đặt các agent CI/CD bên thứ ba, làm giảm nguy cơ bị hack và tấn công.
    * Tiết kiệm tài nguyên RAM/CPU cho các máy App để tập trung chạy ứng dụng Tomcat (không tốn tài nguyên chạy GitLab Runner agent dưới nền).
    * Quản lý tập trung: Bạn chỉ cần cài đặt và cấu hình GitLab Runner trên 1 máy duy nhất (`dev-server`), từ đó quản lý triển khai cho toàn bộ cụm máy phía sau.

#### **Câu 33: Giải thích ý nghĩa của lệnh `ssh-keyscan` được sử dụng trong job `deploy`. Nếu không chạy lệnh này, pipeline GitLab CI/CD sẽ bị treo hoặc lỗi ở bước nào?**
* **Trả lời:**
  * **Ý nghĩa:** Lệnh `ssh-keyscan` dùng để truy vấn mã định danh (fingerprint) khóa công khai của server đích (`192.168.56.21`) và ghi nó vào file `~/.ssh/known_hosts` của Runner.
  * **Nếu không có lệnh này:** Khi Runner chạy lệnh `ssh` lần đầu kết nối sang máy App, SSH client sẽ hiện cảnh báo an toàn và hỏi xác nhận: *"Are you sure you want to continue connecting (yes/no/[fingerprint])?"*. Vì pipeline CI/CD chạy tự động không có tương tác người dùng để gõ chữ `yes`, job sẽ bị treo (hang) mãi mãi cho đến khi bị timeout và thất bại.

#### **Câu 34: Phân tích câu lệnh triển khai qua SSH: `ssh -o StrictHostKeyChecking=no vprofile@192.168.56.21 "docker rm -f $DOCKER_CONTAINER || true && docker run ..."` Tại sao lại phải có cụm từ `|| true` ở sau lệnh xóa container? Nếu bỏ nó đi thì chuyện gì sẽ xảy ra ở lần triển khai đầu tiên?**
* **Trả lời:**
  * **Tác dụng của `|| true`:** Lệnh `docker rm -f $DOCKER_CONTAINER` sẽ bị lỗi (trả về exit code khác 0) nếu container có tên đó chưa hề tồn tại trong hệ thống.
  * Trong Bash, toán tử `|| true` có nghĩa là: *"Nếu lệnh phía trước bị lỗi, hãy bỏ qua lỗi đó và coi như dòng này thực hiện thành công (exit code = 0)"*.
  * **Nếu bỏ `|| true` ở lần deploy đầu tiên:** Vì hệ thống chưa có container cũ nào, lệnh `docker rm` sẽ báo lỗi và trả về exit code khác 0. Điều này làm cho phiên SSH trả về mã lỗi về cho GitLab Runner, Runner sẽ đánh dấu job deploy bị **FAILED** ngay lập tức và dừng pipeline, khiến ứng dụng không bao giờ được chạy.

#### **Câu 35: Tại sao job `showlog` lại phải lặp lại toàn bộ phần `before_script` liên quan đến việc nạp SSH private key và chạy `ssh-keyscan` giống hệt job `deploy`? Bản chất "Stateless" của các job trong GitLab CI/CD là gì?**
* **Trả lời:**
  * **Giải thích:** GitLab CI/CD chạy mỗi job trong một phiên làm việc (hoặc container/session shell) hoàn toàn độc lập và sạch sẽ. Khi job `deploy` chạy xong, toàn bộ môi trường của nó sẽ bị xóa bỏ (bao gồm cả các file khóa tạm thời và tiến trình `ssh-agent`). Khi job `showlog` bắt đầu chạy, nó được khởi tạo trong một môi trường mới tinh và trống trơn, do đó bắt buộc phải thực hiện lại quá trình thiết lập SSH key từ đầu để có quyền kết nối SSH.
  * **Bản chất Stateless:** Có nghĩa là không lưu giữ trạng thái. Các job không chia sẻ bộ nhớ tạm, tiến trình hay cấu hình mạng cục bộ với nhau. Điều này giúp hệ thống an toàn và tránh lỗi rác hệ thống (side-effects).

#### **Câu 36: Giải thích cách tối ưu hóa sự lặp lại của phần cấu hình SSH key trong file cấu hình `.gitlab-ci.yml` bằng cách sử dụng YAML Anchors (`&ssh_setup` và `*ssh_setup`).**
* **Trả lời:**
  * **Cách hoạt động:**
    * Ta định nghĩa một block ẩn (bắt đầu bằng dấu chấm) chứa mã mẫu cấu hình SSH và gán nhãn anchor cho nó bằng ký tự `&`: `.ssh_setup: &ssh_setup ...`
    * Trong các job `deploy` và `showlog`, ta gọi lại mẫu này bằng cú pháp chèn của YAML: `<<: *ssh_setup`
    * Trình biên dịch YAML sẽ tự động copy toàn bộ nội dung của block `.ssh_setup` dán vào vị trí đó. Điều này giúp loại bỏ hoàn toàn việc viết lặp code, giữ cho file gọn gàng và chỉ cần sửa 1 nơi khi có thay đổi.

#### **Câu 37: Làm sao để cấu hình phân quyền để máy Runner (trên `dev-server`) có thể SSH không mật khẩu vào máy App (`vprofile-app01`) dưới quyền user `vprofile`? Giải thích tác dụng của lệnh `ssh-copy-id`.**
* **Trả lời:**
  * **Cách làm:** Ta copy nội dung Public Key của user chạy Runner trên `dev-server` và dán vào file `/home/vprofile/.ssh/authorized_keys` trên máy App.
  * **Tác dụng của `ssh-copy-id`:** Lệnh `ssh-copy-id vprofile@192.168.56.21` tự động hóa toàn bộ việc kết nối, đăng nhập bằng mật khẩu một lần, tự tạo thư mục `.ssh` và file `authorized_keys` trên máy App với phân quyền bảo mật tối ưu nhất (`700` cho thư mục và `600` cho file) mà ta không cần cấu hình thủ công.

#### **Câu 38: Làm thế nào để Docker trên máy App (`vprofile-app01`) có thể tải được image từ Private Registry (`registry.norakyz.site`)? Lệnh xác thực nào được thực thi trước khi pull image?**
* **Trả lời:**
  * Máy App cần phải thực hiện đăng nhập (xác thực) vào Registry trước khi có quyền tải ảnh về.
  * Lệnh xác thực an toàn được thực hiện thông qua SSH trước khi pull:
    ```bash
    echo "$REGISTRY_PASSWORD" | docker login ${REGISTRY_URL} -u ${REGISTRY_USER} --password-stdin
    ```
    *Dùng tham số `--password-stdin` kết hợp với pipe `|` để truyền mật khẩu từ biến ẩn của GitLab giúp mật khẩu không bị lưu lại trong lịch sử lệnh (history) của máy App.*

---

### 4. Triển khai HA & Xử lý sự cố (High Availability & Troubleshooting)

#### **Câu 39: Bạn thiết lập tính năng sẵn sàng cao (High Availability - HA) cho dự án vProfile như thế nào? Giải thích cách sử dụng vòng lặp `for` trong shell script của GitLab CI/CD để tự động deploy ứng dụng lên cả 2 máy App Server.**
* **Trả lời:**
  * **Cấu hình HA:** Triển khai 2 instance Tomcat chạy trên 2 máy ảo độc lập (`vprofile-app01` và `vprofile-app02`). Nginx Load Balancer đứng trước sẽ định tuyến tải và xử lý failover giữa 2 node này.
  * **Sử dụng vòng lặp `for`:** Thay vì viết lặp lại các dòng lệnh deploy dài dòng cho từng IP, ta dùng vòng lặp `for IP in 192.168.56.21 192.168.56.22; do ... done` trong block `script:`. Vòng lặp sẽ tuần tự SSH vào từng IP máy App để thực hiện chuỗi lệnh login registry, pull và run container.

#### **Câu 40: Khi bạn truy cập website qua Load Balancer và nhận lỗi 502 Bad Gateway từ Nginx. Hãy trình bày quy trình 3 bước để bạn cô lập và tìm ra chính xác nguyên nhân lỗi (Troubleshooting workflow).**
* **Trả lời:**
  * **Bước 1 (Kiểm tra trạng thái container):** SSH vào các máy App và chạy lệnh `docker ps` để xem container `vprofile-app-server` có đang chạy (Up) hay không. Nếu container bị tắt hoặc crash, chạy `docker logs vprofile-app-server` để xem log lỗi khởi động của ứng dụng Spring/Tomcat.
  * **Bước 2 (Kiểm tra Log lỗi của Nginx):** SSH vào máy Load Balancer (`vprofile-lb`) và xem log lỗi của Nginx bằng lệnh `sudo tail -n 50 /var/log/nginx/error.log` để xem Nginx đang cố kết nối đến IP:Port nào và bị lỗi gì (Connection refused hay Connection timeout).
  * **Bước 3 (Kiểm tra Tường lửa & Kết nối):** Đứng từ máy Load Balancer, chạy lệnh `curl -I http://192.168.56.21:8080` để kiểm tra xem có kết nối được tới Tomcat không. Nếu bị timeout, kiểm tra trạng thái tường lửa UFW trên máy App bằng lệnh `sudo ufw status` xem có đang chặn IP của Load Balancer hay không.

#### **Câu 41: Trong quá trình chạy pipeline GitLab CI/CD, bạn gặp lỗi: `write (192.168.56.22): No route to host` ở bước `ssh-keyscan`. Lỗi này chỉ ra điều gì và hướng xử lý cụ thể của bạn là gì?**
* **Trả lời:**
  * **Ý nghĩa lỗi:** Máy `dev-server` (nơi chạy Runner) không tìm thấy đường đi mạng để kết nối tới IP `192.168.56.22` (máy `vprofile-app02`).
  * **Nguyên nhân:** Máy ảo `vprofile-app02` hiện tại đang bị tắt (chưa khởi chạy thông qua Vagrant).
  * **Hướng xử lý:** Mở terminal trên máy host Windows và chạy lệnh `vagrant up vprofile-app02` để bật máy ảo này lên. Sau khi máy ảo khởi chạy thành công, chạy lại pipeline trên GitLab.

#### **Câu 42: Khi container ứng dụng Tomcat khởi chạy trên máy App Server, làm thế nào nó biết được địa chỉ IP của Database, Memcached và RabbitMQ để kết nối? Các thông tin kết nối này được cấu hình ở đâu trong mã nguồn dự án vProfile?**
* **Trả lời:**
  * **Cơ chế:** Các thông tin IP kết nối đến Database, Memcached, RabbitMQ được cấu hình động dưới dạng các thuộc tính cấu hình (properties) của Java Spring.
  * **Vị trí cấu hình:** Nằm trong tệp tin cấu hình ứng dụng: `src/main/resources/application.properties` (hoặc trong file cấu hình môi trường tương tự).
  * Khi build Docker Image, các thông số IP này đã được chỉ định trỏ tới đúng các IP tĩnh của các máy ảo tương ứng:
    * DB: `192.168.56.23`
    * Memcached: `192.168.56.24`
    * RabbitMQ: `192.168.56.25`

#### **Câu 43: (Nâng cao) Hiện tại cụm Tomcat có 2 máy App. Khi bạn deploy bằng cách xóa container cũ và chạy container mới, dịch vụ sẽ bị gián đoạn trong vài giây (Downtime). Bạn sẽ đề xuất giải pháp/cải tiến gì cho pipeline để đạt được Zero-downtime Deployment (triển khai không gián đoạn)?**
* **Trả lời:**
  * Đề xuất giải pháp **Rolling Update (Triển khai cuốn chiếu)** kết hợp với **Nginx Health Check / Reload**:
    1. Đầu tiên, ta SSH vào máy `vprofile-app01`, thực hiện deploy (xóa container cũ, chạy container mới). Trong lúc này, máy `vprofile-app02` vẫn chạy bình thường và gánh toàn bộ tải từ người dùng.
    2. Ta viết script đợi cho ứng dụng Tomcat trên `vprofile-app01` khởi động hoàn toàn (bằng cách curl thử cổng 8080 của nó cho đến khi trả về HTTP 200).
    3. Sau khi `vprofile-app01` đã sẵn sàng, ta mới tiến hành SSH sang máy `vprofile-app02` để thực hiện deploy tương tự.
    *Nhờ việc triển khai lần lượt từng máy thay vì cùng lúc, hệ thống luôn có ít nhất một máy chủ ứng dụng hoạt động để phục vụ người dùng, giúp đạt được Zero-downtime.*
