-- PHẦN 1: KHỞI TẠO CẤU TRÚC (DDL)
-- Làm sạch môi trường và tạo Database mới
DROP DATABASE IF EXISTS ShoppingCartDB;
CREATE DATABASE ShoppingCartDB;
USE ShoppingCartDB;
-- Tại bảng CART_ITEMS với các ràng buộc bảo mật
-- Chúng ta sử dụng CHECK để ngăn chặn "bẫy dữ liệu" số lượng âm
CREATE TABLE CART_ITEMS (
    CartItemID INT PRIMARY KEY AUTO_INCREMENT,
    UserID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0), -- Chốt chặn: số lượng phải lớn hơn 0
    AddedDate DATETIME DEFAULT CURRENT_TIMESTAMP,
    -- Đảm bảo mỗi người dùng chỉ có 1 dòng cho mỗi sản phẩm (để dùng UPSERT)
    UNIQUE KEY unique_user_product (UserID, ProductID)
);
-- PHẦN 2: THAO TÁC DỮ LIỆU (DML & DQL)
-- 1. ADD TO CART: Bỏ một lốc sữa (ProductID 101) vào giỏ cho khách hàng (UserID 1)
-- Sử dụng logic "Nếu đã có thì cộng dồn, chưa có thì thêm mới"
INSERT INTO CART_ITEMS (UserID, ProductID, Quantity) 
VALUES (1, 101, 1)
ON DUPLICATE KEY UPDATE Quantity = Quantity + 1;

-- 2. VIEW CART: Trích xuất thông tin giỏ hàng
-- Chúng ta chỉ lấy các cột cần thiết để tối ưu hiệu suất, tránh nghẽn cổ chai
SELECT ProductID, Quantity, AddedDate 
FROM CART_ITEMS 
WHERE UserID = 1;
-- 3. UPDATE QUANTITY: Khách hàng đổi ý, tăng từ 1 lên 5 lốc sữa
-- Sử dụng công thức bắt buộc: UPDATE + SET + WHERE
-- Chốt chặn WHERE UserID đảm bảo không sửa nhầm giỏ hàng của người khác
UPDATE CART_ITEMS 
SET Quantity = 5 
WHERE UserID = 1 AND ProductID = 101;
-- 4. REMOVE ITEM: Xóa lốc sữa khỏi giỏ hàng
-- Sử dụng DELETE kèm WHERE chính xác để tránh thảm họa xóa sạch dữ liệu
DELETE FROM CART_ITEMS 
WHERE UserID = 1 AND ProductID = 101;
-- PHẦN 3: KIỂM TRA SAU CÙNG
-- Kiểm tra lại giỏ hàng của UserID 1 (Kết quả sẽ trống nếu lệnh DELETE thành công)
SELECT * FROM CART_ITEMS WHERE UserID = 1;