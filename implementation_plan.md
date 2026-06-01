# Kế hoạch Triển khai (Implementation Plan) - Dự án vProfile (Cập nhật: Tích hợp Tự động hóa Vagrant)

Kế hoạch này cung cấp quy trình chi tiết từng bước để cấu hình, bảo mật và triển khai hệ thống vProfile trên hạ tầng 6 máy chủ vật lý/ảo (On-premise) thông qua tự động hóa **Vagrant Provisioning**. Các máy chủ chạy dịch vụ trung gian và cơ sở dữ liệu (**Nginx, MySQL, Memcached, RabbitMQ**) được cài đặt chạy trực tiếp (**Native**), trong khi máy chủ ứng dụng (**Tomcat**) được cài đặt và quản lý qua **Docker** bởi user deploy phi root `vprofile`.

---

## 1. Phân bổ Địa chỉ IP và Vai trò Server
Hạ tầng mạng nội bộ sử dụng dải IP từ `192.168.56.20` như sau:

| Tên máy chủ (Hostname) | Địa chỉ IP | Vai trò dịch vụ | Phương thức cài đặt | Script tự động | Cổng dịch vụ |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **vprofile-lb** | `192.168.56.20` | Nginx Load Balancer | **Native** (Dịch vụ OS) | [setup_lb.sh](file:///d:/devopsedu/setup_lb.sh) | 80, 443 |
| **vprofile-app01** | `192.168.56.21` | Application Server 1 (Tomcat 10) | **Docker Container** (User: `vprofile`) | [setup_app.sh](file:///d:/devopsedu/setup_app.sh) | 8080 |
| **vprofile-app02** | `192.168.56.22` | Application Server 2 (Tomcat 10) | **Docker Container** (User: `vprofile`) | [setup_app.sh](file:///d:/devopsedu/setup_app.sh) | 8080 |
| **vprofile-db** | `192.168.56.23` | MySQL Database Server | **Native** (Dịch vụ OS) | [setup_db.sh](file:///d:/devopsedu/setup_db.sh) | 3306 |
| **vprofile-mc** | `192.168.56.24` | Memcached Caching Server | **Native** (Dịch vụ OS) | [setup_mc.sh](file:///d:/devopsedu/setup_mc.sh) | 11211 |
| **vprofile-rmq** | `192.168.56.25` | RabbitMQ Message Broker | **Native** (Dịch vụ OS) | [setup_rmq.sh](file:///d:/devopsedu/setup_rmq.sh) | 5672, 15672 (Admin) |

---

## 2. Tự động hóa Khởi tạo & Cấu hình (Vagrant Provisioning)

Tất cả các máy chủ ảo đều được cấu hình cơ chế tự động cài đặt hệ thống và tường lửa ngay khi khởi động thông qua `Vagrantfile`.

### 2.1. Cấu hình Provision trong Vagrantfile
Trong tệp [Vagrantfile](file:///d:/devopsedu/Vagrantfile), mỗi máy ảo được chỉ định chạy một script cài đặt shell riêng biệt:
```ruby
  config.vm.define "vprofile-lb" do |lb|
    ...
    lb.vm.provision "shell", path: "setup_lb.sh"
  end

  config.vm.define "vprofile-app01" do |app1|
    ...
    app1.vm.provision "shell", path: "setup_app.sh"
  end

  # Các máy chủ khác có cấu hình tương tự cho setup_db.sh, setup_mc.sh, setup_rmq.sh
```

### 2.2. Hoạt động của các Script Cài đặt

1.  **Thiết lập Tài khoản deploy phi root:** 
    Tất cả các script đều tự động tạo user `vprofile` với mật khẩu mặc định `vprofile123` và phân quyền sở hữu mục tiêu chuẩn tại `/projects/vprofile` và `/datas/vprofile` cho tài khoản này.
2.  **Cài đặt Docker (Chỉ trên App Server):**
    Script `setup_app.sh` cài đặt Docker Engine và thêm user `vprofile` vào nhóm `docker` để chạy container mà không cần quyền sudo.
3.  **Cài đặt Dịch vụ Native:**
    Các dịch vụ Nginx, MySQL, Memcached, RabbitMQ được cài đặt trực tiếp lên hệ điều hành của các node tương ứng, tự động khởi chạy và thiết lập cấu hình kết nối mạng (như bind-address cho phép kết nối ngoài).
4.  **Cấu hình Tường lửa UFW tối giản:**
    Mỗi máy chủ sẽ tự động thiết lập tường lửa chỉ chấp nhận các kết nối cần thiết từ các địa chỉ IP cụ thể (ví dụ: máy chủ Database, Memcached và RabbitMQ chỉ chấp nhận các kết nối từ máy chủ ứng dụng Tomcat `192.168.56.21` và `192.168.56.22`).

---

## 3. Quy trình Đóng gói & Triển khai ứng dụng Tomcat

### 3.1. Dockerfile của Ứng dụng VProfile
Sử dụng Multi-stage build tại `/projects/vprofile` để build file WAR với Maven và deploy vào Tomcat 10 JRE 17:
```dockerfile
# Stage 1: Build
FROM maven:3.9-amazoncorretto-17-alpine AS builder
WORKDIR /app
ENV MAVEN_OPTS="-Xmx512m"
COPY pom.xml .
RUN mvn dependency:go-offline -B || true
COPY src ./src
RUN mvn clean package -DskipTests -B

# Stage 2: Deploy
FROM amazoncorretto:17-alpine-jdk

ENV CATALINA_HOME=/usr/local/tomcat
ENV PATH=$CATALINA_HOME/bin:$PATH

RUN apk add --no-cache curl tar \
    && mkdir -p "$CATALINA_HOME" \
    && curl -fsSL https://archive.apache.org/dist/tomcat/tomcat-10/v10.1.24/bin/apache-tomcat-10.1.24.tar.gz | tar -xzf - --strip-components=1 -C "$CATALINA_HOME" \
    && rm -rf "$CATALINA_HOME/webapps/"* \
    && chmod +x "$CATALINA_HOME/bin"/*.sh

RUN addgroup -S vprofile && adduser -S -G vprofile vprofile
COPY --from=builder --chown=vprofile:vprofile /app/target/vprofile-v2.war $CATALINA_HOME/webapps/ROOT.war
RUN chown -R vprofile:vprofile $CATALINA_HOME
USER vprofile
EXPOSE 8080
CMD ["catalina.sh", "run"]
```

### 3.2. Đẩy Image lên Registry cá nhân (Registry domain: `registry.norakyz.site`)
Thực hiện build và push từ máy CI/CD hoặc máy local của lập trình viên:
```bash
docker login registry.norakyz.site
docker build -t registry.norakyz.site/vprofile/vprofile-app:latest ./vprofile-project-local
docker push registry.norakyz.site/vprofile/vprofile-app:latest
```

### 3.3. Triển khai Docker Compose dưới user `vprofile` (trên 2 node App)
Đăng nhập SSH bằng tài khoản `vprofile` trên máy chủ `vprofile-app01` và `vprofile-app02`. Tạo tệp `/datas/vprofile/docker-compose.yml`:
```yaml
version: '3.8'

services:
  tomcat-app:
    image: registry.norakyz.site/vprofile/vprofile-app:latest
    container_name: vprofile-app-server
    restart: always
    ports:
      - "8080:8080"
```
Khởi chạy dịch vụ bằng user `vprofile`:
```bash
cd /datas/vprofile/
docker compose pull
docker compose up -d
```

---

## 4. Các bước Triển khai thực tế

1.  **Bước 1:** Khởi chạy cụm máy ảo bằng lệnh `vagrant up` từ máy host. Toàn bộ hạ tầng sẽ tự động được cài đặt và cấu hình tường lửa.
2.  **Bước 2:** Đăng nhập vào máy chủ ứng dụng `vprofile-app01` (`192.168.56.21`), copy tệp tin `accountsdb.sql` lên đây và thực hiện import cơ sở dữ liệu từ xa (remote import) tới máy chủ Database:
    ```bash
    mysql -h 192.168.56.23 -u vprofile -padmin123 vprofile < /datas/vprofile/accountsdb.sql
    ```
3.  **Bước 3:** Trên cả 2 máy chủ App, đăng nhập dưới tư cách user `vprofile` và khởi chạy các container Tomcat bằng Docker Compose như hướng dẫn ở mục 3.3.

---

## Verification Plan (Kế hoạch Kiểm thử & Xác minh)
*   **MySQL & Cache connection:** Kiểm tra log container ứng dụng Tomcat xem đã nhận kết nối thành công tới Database (`192.168.56.23:3306`), Memcached (`192.168.56.24:11211`) và RabbitMQ (`192.168.56.25:5672`) hay chưa.
*   **Tính sẵn sàng cao (HA):** Tắt tạm thời container ứng dụng trên node 1 và kiểm tra xem người dùng có tiếp tục sử dụng bình thường thông qua Nginx Load Balancer hay không.
