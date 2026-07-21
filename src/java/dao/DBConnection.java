package dao;

import java.io.IOException;
import java.io.InputStream;
import java.sql.Connection;
import java.sql.DriverManager;
import java.sql.SQLException;
import java.util.Properties;

public class DBConnection {

    private static final Properties DB_CONFIG = loadConfig();

    private static Properties loadConfig() {
        Properties props = new Properties();
        props.setProperty("db.server", "127.0.0.1");
        props.setProperty("db.port", "1433");
        props.setProperty("db.name", "dai");
        props.setProperty("db.username", "sa");
        props.setProperty("db.password", "123");

        try (InputStream in = DBConnection.class.getClassLoader().getResourceAsStream("db.properties")) {
            if (in != null) {
                props.load(in);
            }
        } catch (IOException e) {
            System.err.println("Không đọc được db.properties, dùng cấu hình mặc định.");
        }
        return props;
    }

    private static String buildUrl() {
        String server = DB_CONFIG.getProperty("db.server", "localhost");
        String port = DB_CONFIG.getProperty("db.port", "1433");
        String database = DB_CONFIG.getProperty("db.name", "dai");
        return "jdbc:sqlserver://" + server + ":" + port
                + ";databaseName=" + database
                + ";encrypt=false;trustServerCertificate=true;";
    }

    public static Connection getConnection() throws SQLException {
        try {
            Class.forName("com.microsoft.sqlserver.jdbc.SQLServerDriver");
        } catch (ClassNotFoundException e) {
            throw new SQLException("Không tìm thấy driver SQL Server JDBC: " + e.getMessage(), e);
        }

        String username = DB_CONFIG.getProperty("db.username", "sa");
        String password = DB_CONFIG.getProperty("db.password", "123");

        try {
            Connection conn = DriverManager.getConnection(buildUrl(), username, password);
            System.out.println("Kết nối SQL Server thành công!");
            return conn;
        } catch (SQLException e) {
            System.err.println("Lỗi kết nối SQL Server: " + e.getMessage());
            throw e;
        }
    }

    public static void main(String[] args) {
        try (Connection testConn = getConnection()) {
            System.out.println("Test kết nối OK.");
        } catch (SQLException e) {
            System.err.println("Test kết nối thất bại: " + e.getMessage());
        }
    }
}
