<%@ page import="java.util.*, com.skillexchange.util.DBConnection, java.sql.*" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
%>
<!DOCTYPE html>
<html>
<head>
    <title>My Matches</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Your Skill Matches</h2>
            <a href="dashboard.jsp" class="btn">Back to Dashboard</a>
        </div>
        
        <div class="matches-list">
            <%
                String sql = "SELECT DISTINCT u.username, u.email, s1.skill_name as they_teach, s2.skill_name as i_teach " +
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
                    
                    boolean hasMatches = false;
                    while (rs.next()) {
                        hasMatches = true;
            %>
                        <div class="match-card">
                            <h3><%= rs.getString("username") %></h3>
                            <p><strong>They can teach:</strong> <%= rs.getString("they_teach") %></p>
                            <p><strong>You can teach:</strong> <%= rs.getString("i_teach") %></p>
                            <p><strong>Contact:</strong> <%= rs.getString("email") %></p>
                            <div class="match-score">Match: 100%</div>
                        </div>
            <%
                    }
                    
                    if (!hasMatches) {
            %>
                        <p class="no-matches">No matches found yet. Add more skills to find matches!</p>
            <%
                    }
                } catch (SQLException e) {
                    e.printStackTrace();
                }
            %>
        </div>
    </div>
</body>
</html>