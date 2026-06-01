# Mô hình Triển khai (Deployment Model) - Dự án vProfile

## 1. Sơ đồ Kiến trúc Hệ thống
Hệ thống được thiết kế theo kiến trúc **Multi-tier (Nhiều lớp)** tích hợp **Cân bằng tải (Load Balancing)**, **Bộ nhớ đệm (Caching)** và **Hàng đợi tin nhắn (Message Queue)** nhằm tối ưu hóa hiệu năng, tăng khả năng mở rộng (Scalability) và đảm bảo tính sẵn sàng cao (High Availability - HA).

*Sơ đồ luồng xử lý:*

```mermaid
graph TD
    User([Người dùng / Clients]) -->|HTTP/HTTPS| LB[Load Balancer: Nginx]
    
    subgraph Lớp Ứng dụng (Application Layer - HA)
        LB -->|Cân bằng tải| Tomcat1[Tomcat Instance 1]
        LB -->|Cân bằng tải| Tomcat2[Tomcat Instance 2]
        Tomcat1 <--> NFS[(Shared Storage: NFS)]
        Tomcat2 <--> NFS
    end

    subgraph Lớp Lưu trữ & Hỗ trợ (Storage & Middleware Layer)
        Tomcat1 & Tomcat2 -->|Session & Query Cache| MC[Memcached Active/Standby]
        Tomcat1 & Tomcat2 -->|Xử lý bất đồng bộ| RMQ[RabbitMQ Message Broker]
        Tomcat1 & Tomcat2 -->|Lưu trữ chính| MySQL[(MySQL Database Server)]
    end

    style LB fill:#f9f,stroke:#333,stroke-width:2px
    style Tomcat1 fill:#bbf,stroke:#333,stroke-width:1px
    style Tomcat2 fill:#bbf,stroke:#333,stroke-width:1px
    style MC fill:#bfb,stroke:#333,stroke-width:1px
    style RMQ fill:#fdb,stroke:#333,stroke-width:1px
    style MySQL fill:#fbb,stroke:#333,stroke-width:1px
```

---

## 2. Chi tiết các Thành phần Hệ thống

### 2.1. Lớp Tiếp nhận và Cân bằng tải (Load Balancer & Reverse Proxy)
*   **Thành phần:** **Nginx**
*   **Nhiệm vụ:**
    *   Tiếp nhận tất cả các yêu cầu HTTP/HTTPS từ phía Client (trình duyệt, thiết bị di động).
    *   Phân phối tải (Load Balancing) đến cụm máy chủ ứng dụng Tomcat phía sau nhằm tránh quá tải cục bộ.
    *   Đóng vai trò như một **Reverse Proxy** để bảo vệ và che giấu cấu trúc mạng nội bộ.
    *   Có thể cấu hình để lưu trữ và phục vụ trực tiếp các tài nguyên tĩnh (Static Content: CSS, JS, hình ảnh) để tối ưu tốc độ tải trang.

### 2.2. Lớp Ứng dụng (Application Server Layer)
*   **Thành phần:** **Apache Tomcat Server**
*   **Đặc điểm:**
    *   Chạy ứng dụng Java Spring MVC được đóng gói dưới dạng file `.war`.
    *   Được triển khai trên **nhiều máy chủ/instance** (Clustering) để đảm bảo tính sẵn sàng cao (High Availability). Nếu một máy chủ bị lỗi, các máy chủ còn lại vẫn duy trì hoạt động của hệ thống.
    *   Các instance Tomcat kết nối chung đến **NFS (Network File System)** để đồng bộ hóa và lưu trữ các tệp tin do người dùng tải lên.

### 2.3. Lớp Bộ nhớ đệm (Caching Layer)
*   **Thành phần:** **Memcached** (Cấu hình Active tại `mc01:11211` và Standby dự phòng tại `127.0.0.2:11211`).
*   **Nhiệm vụ:**
    *   Lưu trữ phiên làm việc (Session Store) tập trung. Giúp người dùng giữ nguyên trạng thái đăng nhập khi Load Balancer điều hướng yêu cầu qua lại giữa các máy chủ Tomcat.
    *   Bộ nhớ đệm cho các kết quả truy vấn database phức tạp hoặc lặp lại thường xuyên, giảm tải đáng kể cho hệ thống cơ sở dữ liệu phía sau.

### 2.4. Lớp Hàng đợi Tin nhắn (Message Broker)
*   **Thành phần:** **RabbitMQ** (`rmq01:5672`)
*   **Nhiệm vụ:**
    *   Xử lý các tác vụ nền bất đồng bộ (Asynchronous Tasks) như: gửi email đăng ký, xử lý thông báo, xuất dữ liệu báo cáo...
    *   Tách biệt các tác vụ tốn thời gian ra khỏi luồng xử lý chính của Tomcat, giúp giải phóng tài nguyên CPU/Memory của Tomcat nhanh chóng để xử lý các yêu cầu tiếp theo của khách hàng.

### 2.5. Lớp Cơ sở Dữ liệu (Database Layer)
*   **Thành phần:** **MySQL Database** (`db01:3306`)
*   **Nhiệm vụ:**
    *   Cơ sở dữ liệu quan hệ chính của toàn bộ ứng dụng, chịu trách nhiệm lưu trữ các thông tin có cấu trúc như người dùng, phân quyền (`role`, `user_role`), cấu hình ứng dụng...
    *   Khởi tạo dữ liệu từ các file SQL dump đi kèm dự án (`accountsdb.sql` / `db_backup.sql`).

---

## 3. Quy trình Xử lý Yêu cầu (Request Workflow)

1.  **Gửi yêu cầu:** Người dùng gửi request -> Đi tới **Nginx**.
2.  **Cân bằng tải:** **Nginx** tiếp nhận và chuyển tiếp request đến một máy chủ **Tomcat** còn trống trong cụm.
3.  **Xử lý tại Ứng dụng:** Máy chủ **Tomcat** xử lý logic nghiệp vụ:
    *   Xác thực phiên làm việc thông qua thông tin lưu trữ tại **Memcached**.
    *   Truy vấn hoặc ghi dữ liệu xuống **MySQL Database** (hoặc truy xuất nhanh từ bộ nhớ đệm **Memcached**).
    *   Đẩy các tác vụ phụ mất nhiều thời gian vào hàng đợi **RabbitMQ**.
4.  **Trả kết quả:** **Tomcat** hoàn tất xử lý và gửi phản hồi lại cho **Nginx**, sau đó **Nginx** chuyển kết quả hiển thị về cho thiết bị của người dùng.

---

## 4. Các Đặc tính Nổi bật của Mô hình
*   **Tính sẵn sàng cao (High Availability):** Thiết kế sẵn sàng đối phó với lỗi của bất kỳ thành phần đơn lẻ nào (máy chủ ứng dụng lỗi, máy chủ cache lỗi...) mà không làm dừng hoạt động của hệ thống.
*   **Khả năng mở rộng linh hoạt (Scalability):** Dễ dàng mở rộng chiều ngang (thêm máy chủ Tomcat, thêm node DB replica...) khi lượng người dùng tăng cao.
*   **Hiệu năng tối ưu (Performance):** Kết hợp đồng bộ giữa Caching (Memcached) và Asynchronous Processing (RabbitMQ) giúp tối đa hóa tốc độ phản hồi của hệ thống.
