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
-- Table structure for table `storage`
--

DROP TABLE IF EXISTS `storage`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `storage` (
  `storageID` int NOT NULL AUTO_INCREMENT,
  `cityID` int NOT NULL,
  `companyName` varchar(100) NOT NULL,
  `contactPerson` varchar(100) DEFAULT NULL,
  `contactNumber` varchar(15) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `status` tinyint(1) DEFAULT '1',
  `address` varchar(255) DEFAULT NULL,
  PRIMARY KEY (`storageID`),
  KEY `cityID` (`cityID`),
  CONSTRAINT `storage_ibfk_1` FOREIGN KEY (`cityID`) REFERENCES `city` (`cityID`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `storage`
--

LOCK TABLES `storage` WRITE;
/*!40000 ALTER TABLE `storage` DISABLE KEYS */;
INSERT INTO `storage` VALUES (1,1,'NCR Cold Storage','Mark Cruz','09175550001','ncr.store@example.com',1,'Quezon City'),(2,2,'Manila Agri Storage','Joan Lim','09175550002','manila.store@example.com',1,'Manila'),(3,3,'Pampanga Depot','Leo Santos','09175550003','pampanga.store@example.com',1,'San Fernando'),(4,4,'Laguna Warehouse','Ria Reyes','09175550004','laguna.store@example.com',1,'Calamba'),(5,5,'Bicol Storage','Don Garcia','09175550005','bicol.store@example.com',1,'Legazpi'),(6,6,'Iloilo Storage','Mara Ramos','09175550006','iloilo.store@example.com',1,'Iloilo City'),(7,7,'Cebu Cold Chain','Ben Cruz','09175550007','cebu.store@example.com',1,'Cebu City'),(8,8,'Tacloban Agri Hub','Gina Diaz','09175550008','tacloban.store@example.com',1,'Tacloban'),(9,9,'Zamboanga Agri Hub','Vic Uy','09175550009','zamboanga.store@example.com',1,'Zamboanga City'),(10,10,'Laoag Storage','Ivy Paje','09175550010','laoag.store@example.com',1,'Laoag');
/*!40000 ALTER TABLE `storage` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2025-11-19 11:16:55
