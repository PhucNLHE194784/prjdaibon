package servlet;

import dao.DiscountCodeDAO;
import java.io.IOException;
import java.io.PrintWriter;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import model.DiscountCode;

@WebServlet(name = "DiscountServlet", urlPatterns = {"/cart/discount"})
public class DiscountServlet extends HttpServlet {

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        String code = request.getParameter("code");
        response.setContentType("application/json; charset=UTF-8");
        PrintWriter out = response.getWriter();

        if (code == null || code.trim().isEmpty()) {
            out.print("{\"success\":false, \"message\":\"Mã giảm giá không hợp lệ.\"}");
            out.flush();
            return;
        }

        DiscountCodeDAO dcDAO = new DiscountCodeDAO();
        DiscountCode dc = dcDAO.findByCode(code.trim());

        if (dc != null) {
            out.print("{"
                    + "\"success\":true,"
                    + "\"percent\":" + dc.getPercentDiscount() + ","
                    + "\"maxDiscount\":" + dc.getMaxDiscount() + ","
                    + "\"message\":\"Áp dụng mã giảm giá thành công! Giảm ngay " + dc.getPercentDiscount() + "%.\""
                    + "}");
        } else {
            out.print("{\"success\":false, \"message\":\"Mã giảm giá đã hết hạn hoặc không tồn tại.\"}");
        }
        out.flush();
    }
}
