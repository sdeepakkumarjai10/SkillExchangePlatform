<%@ page import="java.sql.*, com.skillexchange.util.DBConnection" %>
<%@ page language="java" contentType="text/html; charset=UTF-8" %>
<%
    Integer userId = (Integer) session.getAttribute("userId");
    if (userId == null) {
        response.sendRedirect("login.jsp");
        return;
    }
    String username = (String) session.getAttribute("username");
%>
<!DOCTYPE html>
<html>
<head>
    <title>Dashboard</title>
    <link rel="stylesheet" href="css/style.css">
</head>
<body>
    <div class="container">
        <div class="header">
            <h2>Welcome, <%= username %>!</h2>
            <a href="matches.jsp" class="btn">Find Matches</a>
            <a href="index.jsp" class="btn">Logout</a>
        </div>
        
        <% if (request.getParameter("msg") != null) { %>
            <p class="success">Action successful!</p>
        <% } %>
        
        <h3>Add New Skill</h3>
        <form action="skill" method="post" class="skill-form">
            <input type="hidden" name="action" value="add">
            <input type="text" name="skillName" placeholder="Skill Name" required>
            <select name="skillType" required>
                <option value="">Select Type</option>
                <option value="teach">I can teach</option>
                <option value="learn">I want to learn</option>
            </select>
            <button type="submit" class="btn">Add Skill</button>
        </form>
        
        <h3>My Skills</h3>
        <div class="skills-grid">
            <%
                try (Connection conn = DBConnection.getConnection()) {
                    String sql = "SELECT * FROM skills WHERE user_id = ? ORDER BY skill_type";
                    PreparedStatement stmt = conn.prepareStatement(sql);
                    stmt.setInt(1, userId);
                    ResultSet rs = stmt.executeQuery();
                    
                    while (rs.next()) {
                        String type = rs.getString("skill_type");
                        String bgColor = "teach".equals(type) ? "#4CAF50" : "#2196F3";
            %>
                        <div class="skill-card" style="background:<%= bgColor %>">
                            <h4><%= rs.getString("skill_name") %></h4>
                            <p><%= type.toUpperCase() %></p>
                            <form action="skill" method="post" style="display:inline">
                                <input type="hidden" name="action" value="delete">
                                <input type="hidden" name="skillId" value="<%= rs.getInt("id") %>">
                                <button type="submit" class="btn-delete">Delete</button>
                            </form>
                        </div>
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