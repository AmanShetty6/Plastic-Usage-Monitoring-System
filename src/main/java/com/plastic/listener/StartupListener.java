package com.plastic.listener;

import javax.servlet.ServletContextEvent;
import javax.servlet.ServletContextListener;
import javax.servlet.annotation.WebListener;

@WebListener
public class StartupListener implements ServletContextListener {

    @Override
    public void contextInitialized(ServletContextEvent sce) {
        System.out.println("\n" + "=".repeat(60));
        System.out.println("  🌱 PLASTIC USAGE MONITORING SYSTEM - STARTED SUCCESSFULLY 🌱");
        System.out.println("=".repeat(60));
        System.out.println();
        System.out.println("  🏠 HOME PAGE:     http://localhost:8082/plastic-usage-monitoring/");
        System.out.println("  👤 USER LOGIN:    http://localhost:8082/plastic-usage-monitoring/login");
        System.out.println("  🔐 ADMIN LOGIN:   http://localhost:8082/plastic-usage-monitoring/admin-login");
        System.out.println("  📊 DATABASE:      http://localhost:8082/plastic-usage-monitoring/database");
        System.out.println();
        System.out.println("  💡 DEFAULT LOGIN:");
        System.out.println("     Admin:  admin / password");
        System.out.println("     User:   john_doe / password");
        System.out.println("     User:   jane_smith / password");
        System.out.println();
        System.out.println("=".repeat(60));
        System.out.println();
    }

    @Override
    public void contextDestroyed(ServletContextEvent sce) {
        System.out.println("\n🛑 Plastic Usage Monitoring System - STOPPED\n");
    }
}
