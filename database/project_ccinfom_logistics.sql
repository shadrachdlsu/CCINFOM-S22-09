-- MySQL dump 10.13  Distrib 8.0.44, for Win64 (x86_64)
--
-- Host: localhost    Database: project_ccinfom
-- ------------------------------------------------------
-- Server version	9.4.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `logistics`
--

DROP TABLE IF EXISTS `logistics`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `logistics` (
  `logisticID` int NOT NULL AUTO_INCREMENT,
  `cityID` int NOT NULL,
  `licenseplate` varchar(9) NOT NULL,
  `contactPerson` varchar(100) DEFAULT NULL,
  `contactNumber` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `status` tinyint(1) DEFAULT '1',
  `vehicleTypeID` int NOT NULL,
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`logisticID`),
  KEY `cityID` (`cityID`),
  KEY `vehicleTypeID` (`vehicleTypeID`),
  CONSTRAINT `logistics_ibfk_1` FOREIGN KEY (`cityID`) REFERENCES `city` (`cityID`),
  CONSTRAINT `logistics_ibfk_2` FOREIGN KEY (`vehicleTypeID`) REFERENCES `vehicletypes` (`vehicleTypeID`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `logistics`
--

LOCK TABLES `logistics` WRITE;
/*!40000 ALTER TABLE `logistics` DISABLE KEYS */;
INSERT INTO `logistics` VALUES (1,1,'NCR-001','Allan Cruz','09200000001','metromove@example.com',1,3,'Quezon City'),(2,1,'NCR-002','Betty Lee','09200000002','ncrexpress@example.com',1,1,'Quezon City'),(3,2,'MAN-001','Carlo Lim','09200000003','baycity@example.com',1,4,'Manila'),(4,3,'PAM-001','Dion Santos','09200000004','pampangahaul@example.com',1,5,'San Fernando'),(5,4,'LAG-001','Ella Reyes','09200000005','lagunamove@example.com',1,2,'Calamba'),(6,5,'BIC-001','Fredo Garcia','09200000006','bicolcarrier@example.com',1,4,'Legazpi'),(7,7,'CEB-001','Gerry Cruz','09200000007','cebfreight@example.com',1,6,'Cebu City'),(8,6,'ILO-001','Hera Ramos','09200000008','iloilodel@example.com',1,3,'Iloilo City'),(9,8,'TAC-001','Ian Diaz','09200000009','taclobantrans@example.com',1,7,'Tacloban'),(10,9,'ZAM-001','Jenny Uy','09200000010','zambocargo@example.com',1,8,'Zamboanga City');
/*!40000 ALTER TABLE `logistics` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-19 11:16:54
