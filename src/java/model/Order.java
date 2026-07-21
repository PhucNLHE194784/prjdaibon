package model;

import java.math.BigDecimal;
import java.sql.Timestamp;
import java.util.List;

public class Order {
    private int orderId;
    private int userId;
    private String customerName;
    private String customerPhone;
    private String customerAddress;
    private String paymentMethod;
    private String discountCode;
    private BigDecimal discountAmount;
    private BigDecimal totalPrice;
    private Timestamp orderDate;
    private String status;

    // Display fields
    private String username;
    private List<OrderDetail> orderDetails;

    // Compatibility fields (for easy integration with existing views)
    private int productId;
    private int quantity;
    private String productName;
    private String productImageUrl;

    public Order() {
    }

    public int getOrderId() {
        return orderId;
    }

    public void setOrderId(int orderId) {
        this.orderId = orderId;
    }

    public int getUserId() {
        return userId;
    }

    public void setUserId(int userId) {
        this.userId = userId;
    }

    public String getCustomerName() {
        return customerName;
    }

    public void setCustomerName(String customerName) {
        this.customerName = customerName;
    }

    public String getCustomerPhone() {
        return customerPhone;
    }

    public void setCustomerPhone(String customerPhone) {
        this.customerPhone = customerPhone;
    }

    public String getCustomerAddress() {
        return customerAddress;
    }

    public void setCustomerAddress(String customerAddress) {
        this.customerAddress = customerAddress;
    }

    public String getPaymentMethod() {
        return paymentMethod;
    }

    public void setPaymentMethod(String paymentMethod) {
        this.paymentMethod = paymentMethod;
    }

    public String getDiscountCode() {
        return discountCode;
    }

    public void setDiscountCode(String discountCode) {
        this.discountCode = discountCode;
    }

    public BigDecimal getDiscountAmount() {
        return discountAmount;
    }

    public void setDiscountAmount(BigDecimal discountAmount) {
        this.discountAmount = discountAmount;
    }

    public BigDecimal getTotalPrice() {
        return totalPrice;
    }

    public void setTotalPrice(BigDecimal totalPrice) {
        this.totalPrice = totalPrice;
    }

    public Timestamp getOrderDate() {
        return orderDate;
    }

    public void setOrderDate(Timestamp orderDate) {
        this.orderDate = orderDate;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public String getUsername() {
        return username;
    }

    public void setUsername(String username) {
        this.username = username;
    }

    public List<OrderDetail> getOrderDetails() {
        return orderDetails;
    }

    public void setOrderDetails(List<OrderDetail> orderDetails) {
        this.orderDetails = orderDetails;
    }

    // Compatibility Getters/Setters
    public int getProductId() {
        if (productId == 0 && orderDetails != null && !orderDetails.isEmpty()) {
            return orderDetails.get(0).getProductId();
        }
        return productId;
    }

    public void setProductId(int productId) {
        this.productId = productId;
    }

    public int getQuantity() {
        if (quantity == 0 && orderDetails != null && !orderDetails.isEmpty()) {
            return orderDetails.stream().mapToInt(OrderDetail::getQuantity).sum();
        }
        return quantity;
    }

    public void setQuantity(int quantity) {
        this.quantity = quantity;
    }

    public String getProductName() {
        if (productName == null && orderDetails != null && !orderDetails.isEmpty()) {
            String firstProd = orderDetails.get(0).getProductName();
            if (orderDetails.size() > 1) {
                return firstProd + " (và " + (orderDetails.size() - 1) + " sản phẩm khác)";
            }
            return firstProd;
        }
        return productName;
    }

    public void setProductName(String productName) {
        this.productName = productName;
    }

    public String getProductImageUrl() {
        if (productImageUrl == null && orderDetails != null && !orderDetails.isEmpty()) {
            return orderDetails.get(0).getProductImageUrl();
        }
        return productImageUrl;
    }

    public void setProductImageUrl(String productImageUrl) {
        this.productImageUrl = productImageUrl;
    }
}
