package com.plastic;

import org.apache.catalina.WebResourceRoot;
import org.apache.catalina.core.StandardContext;
import org.apache.catalina.startup.Tomcat;
import org.apache.catalina.webresources.DirResourceSet;
import org.apache.catalina.webresources.StandardRoot;

import java.io.File;

public class Main {
    public static void main(String[] args) throws Exception {
        String webappDirLocation = "src/main/webapp/";
        Tomcat tomcat = new Tomcat();
        
        // Set port
        tomcat.setPort(8082);
        // Ensure default HTTP connector is created
        tomcat.getConnector();
        
        // Set base directory
        tomcat.setBaseDir(".");
        
        // Add webapp (use project context path)
        String contextPath = "/plastic-usage-monitoring";
        StandardContext ctx = (StandardContext) tomcat.addWebapp(contextPath,
            new File(webappDirLocation).getAbsolutePath());
        
        // Declare application location
        File additionWebInfClasses = new File("target/classes");
        WebResourceRoot resources = new StandardRoot(ctx);
        resources.addPreResources(new DirResourceSet(resources, "/WEB-INF/classes", 
            additionWebInfClasses.getAbsolutePath(), "/"));
        ctx.setResources(resources);
        
        System.out.println("=========================================");
        System.out.println("  Plastic Usage Monitoring System");
        System.out.println("=========================================");
        System.out.println("Server starting on http://localhost:8082" + contextPath + "/");
        System.out.println("Login credentials:");
        System.out.println("  Username: admin, Password: password");
        System.out.println("  Username: john_doe, Password: password");
        System.out.println("  Username: jane_smith, Password: password");
        System.out.println("=========================================");
        
        tomcat.start();
        tomcat.getServer().await();
    }
}
