package com.skillexchange.servlet;

import com.skillexchange.util.DBConnection;
import javax.servlet.*;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.*;
import java.io.IOException;
import java.sql.*;
import java.util.*;

@WebServlet("/match")
public class MatchServlet extends HttpServlet {
    
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        HttpSession session = request.getSession();
        Integer userId = (Integer) session.getAttribute("userId");
        
        if (userId == null) {
            response.sendRedirect("login.jsp");
            return;
        }
        
        List<Map> matches = findMatches(userId);
        request.setAttribute("matches", matches);
        request.getRequestDispatcher("matches.jsp").forward(request, response);
    }
    
    private List<Map> findMatches(int userId) {
        List<Map> matches = new ArrayList<>();
        
        // Find users where: they teach what I want to learn AND I teach what they want to learn
        String sql = "SELECT DISTINCT u.username, s1.skill_name as they_teach, s2.skill_name as i_teach " +
                     "FROM skills s1 " +
                     "JOIN users u ON s1.user_id = u.id " +
                     "JOIN skills s2 ON s1.user_id = s2.user_id " +
                     "WHERE s1.skill_name IN (SELECT skill_name FROM skills WHERE user_id = ? AND skill_type = 'learn') " +
                     "AND s1.skill_type = 'teach' " +
                     "AND s2.skill_name IN (SELECT skill_name FROM skills WHERE user_id = ? AND skill_type = 'teach') " +
                     "AND s2.skill_type = 'learn' " +
                     "AND s1.user_id != ?";
        
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, userId);
            stmt.setInt(2, userId);
            stmt.setInt(3, userId);
            ResultSet rs = stmt.executeQuery();
            
            while (rs.next()) {
                Map match = new HashMap<>();
                match.put("username", rs.getString("username"));
                match.put("theyTeach", rs.getString("they_teach"));
                match.put("iTeach", rs.getString("i_teach"));
                matches.add(match);
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return matches;
    }
}