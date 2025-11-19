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
-- Table structure for table `clients`
--

DROP TABLE IF EXISTS `clients`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `clients` (
  `clientID` int NOT NULL AUTO_INCREMENT,
  `clientTypeID` int NOT NULL,
  `cityID` int NOT NULL,
  `name` varchar(100) NOT NULL,
  `contactNumber` varchar(50) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `status` tinyint(1) DEFAULT '1',
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`clientID`),
  KEY `clientTypeID` (`clientTypeID`),
  KEY `cityID` (`cityID`),
  CONSTRAINT `clients_ibfk_1` FOREIGN KEY (`clientTypeID`) REFERENCES `clienttypes` (`clientTypeID`),
  CONSTRAINT `clients_ibfk_2` FOREIGN KEY (`cityID`) REFERENCES `city` (`cityID`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `clients`
--

LOCK TABLES `clients` WRITE;
/*!40000 ALTER TABLE `clients` DISABLE KEYS */;
INSERT INTO `clients` VALUES (1,1,1,'ABC Retail Mart','09300000001','abc.mart@example.com',1,'QC'),(2,2,1,'Mega Supermarket','09300000002','mega.super@example.com',1,'QC'),(3,3,2,'Manila Resto Group','09300000003','manila.resto@example.com',1,'Manila'),(4,4,3,'Pampanga Hotel','09300000004','pamp.hotel@example.com',1,'San Fernando'),(5,5,4,'Laguna Canteen','09300000005','laguna.canteen@example.com',1,'Calamba'),(6,6,5,'Bicol University','09300000006','bicol.uni@example.com',1,'Legazpi'),(7,7,7,'Cebu Wholesaler','09300000007','cebu.wholesale@example.com',1,'Cebu City'),(8,8,6,'Iloilo Distributor','09300000008','iloilo.dist@example.com',1,'Iloilo City'),(9,9,8,'Tacloban Online Shop','09300000009','tacloban.online@example.com',1,'Tacloban'),(10,10,9,'Zamboanga Buyer','09300000010','zambo.buyer@example.com',1,'Zamboanga City');
/*!40000 ALTER TABLE `clients` ENABLE KEYS */;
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
