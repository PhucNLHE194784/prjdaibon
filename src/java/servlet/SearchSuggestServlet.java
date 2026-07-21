package servlet;

import dao.ProductDAO;
import java.io.IOException;
import java.io.PrintWriter;
import java.util.ArrayList;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.Product;

@WebServlet(name = "SearchSuggestServlet", urlPatterns = {"/search/suggest"})
public class SearchSuggestServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String query = request.getParameter("q");
        
        List<String> suggestions = new ArrayList<>();
        List<Product> products = new ArrayList<>();
        
        if (query != null && !query.trim().isEmpty()) {
            String qLower = query.toLowerCase().trim();
            
            // 1. Tạo từ khóa gợi ý dựa trên truy vấn
            if (qLower.contains("iphone") || qLower.contains("ip") || qLower.contains("apple")) {
                suggestions.add("Điện thoại iPhone (Apple)");
                suggestions.add("Adapter sạc Apple chính hãng");
            } else if (qLower.contains("samsung") || qLower.contains("sam") || qLower.contains("galaxy")) {
                suggestions.add("Điện thoại Samsung Galaxy");
                suggestions.add("Sạc nhanh Samsung Type-C");
            } else if (qLower.contains("oppo") || qLower.contains("find") || qLower.contains("reno")) {
                suggestions.add("Điện thoại Oppo Reno & Find Series");
                suggestions.add("Sạc nhanh SuperVOOC Oppo");
            } else {
                suggestions.add("Điện thoại di động chính hãng");
                suggestions.add("Phụ kiện cáp sạc cao cấp");
            }
            
            // 2. Tìm top 5 sản phẩm tương ứng từ database
            ProductDAO productDAO = new ProductDAO();
            products = productDAO.searchTop5(query);
        }
        
        // 3. Trả về JSON
        response.setContentType("application/json; charset=UTF-8");
        PrintWriter out = response.getWriter();
        out.print(buildJsonResult(suggestions, products));
        out.flush();
    }

    private String buildJsonResult(List<String> suggestions, List<Product> products) {
        StringBuilder json = new StringBuilder("{");
        
        // Suggestions list
        json.append("\"suggestions\":[");
        for (int i = 0; i < suggestions.size(); i++) {
            json.append("\"").append(escapeJson(suggestions.get(i))).append("\"");
            if (i < suggestions.size() - 1) {
                json.append(",");
            }
        }
        json.append("],");
        
        // Products list
        json.append("\"products\":[");
        for (int i = 0; i < products.size(); i++) {
            Product p = products.get(i);
            long priceVal = p.getPrice() != null ? p.getPrice().longValue() : 0;
            String formattedPrice = String.format("%,d", priceVal) + " ₫";
            
            json.append("{")
                .append("\"id\":").append(p.getProductId()).append(",")
                .append("\"name\":\"").append(escapeJson(p.getName())).append("\",")
                .append("\"price\":").append(priceVal).append(",")
                .append("\"formattedPrice\":\"").append(formattedPrice).append("\",")
                .append("\"imageUrl\":\"").append(escapeJson(p.getImageUrl())).append("\"")
                .append("}");
            if (i < products.size() - 1) {
                json.append(",");
            }
        }
        json.append("]");
        
        json.append("}");
        return json.toString();
    }

    private String escapeJson(String s) {
        if (s == null) return "";
        return s.replace("\\", "\\\\")
                .replace("\"", "\\\"")
                .replace("\n", "\\n")
                .replace("\r", "\\r")
                .replace("\t", "\\t");
    }
}
