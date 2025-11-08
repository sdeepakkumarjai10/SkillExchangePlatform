package com.skillexchange.servlet;

import com.skillexchange.util.DBConnection;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;

@WebServlet("/skill")
public class SkillServlet extends HttpServlet {
    
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        String action = request.getParameter("action");
        
        if ("add".equals(action)) {
            addSkill(request, response, userId);
        } else if ("delete".equals(action)) {
            deleteSkill(request, response);
        }
    }
    
    private void addSkill(HttpServletRequest request, HttpServletResponse response, int userId) 
            throws ServletException, IOException {
        String skillName = request.getParameter("skillName");
        String skillType = request.getParameter("skillType");
        
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "INSERT INTO skills (user_id, skill_name, skill_type) VALUES (?, ?, ?)";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, userId);
            stmt.setString(2, skillName);
            stmt.setString(3, skillType);
            stmt.executeUpdate();
            response.sendRedirect("dashboard.jsp?msg=added");
        } catch (SQLException e) {
            e.printStackTrace();
            response.sendRedirect("dashboard.jsp?error=true");
        }
    }
    
    private void deleteSkill(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        int skillId = Integer.parseInt(request.getParameter("skillId"));
        
        try (Connection conn = DBConnection.getConnection()) {
            String sql = "DELETE FROM skills WHERE id = ?";
            PreparedStatement stmt = conn.prepareStatement(sql);
            stmt.setInt(1, skillId);
            stmt.executeUpdate();
            response.sendRedirect("dashboard.jsp?msg=deleted");
        } catch (SQLException e) {
            e.printStackTrace();
        }
    }
}