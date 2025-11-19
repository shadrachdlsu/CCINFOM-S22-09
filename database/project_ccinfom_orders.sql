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
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `orderID` int NOT NULL AUTO_INCREMENT,
  `clientID` int NOT NULL,
  `logisticID` int DEFAULT NULL,
  `orderDate` date NOT NULL,
  `statusID` int NOT NULL,
  `remarks` varchar(255) DEFAULT NULL,
  `deliveryAddress` varchar(255) DEFAULT NULL,
  `deliveryCityID` int DEFAULT NULL,
  PRIMARY KEY (`orderID`),
  KEY `clientID` (`clientID`),
  KEY `logisticID` (`logisticID`),
  KEY `statusID` (`statusID`),
  KEY `deliveryCityID` (`deliveryCityID`),
  CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`clientID`) REFERENCES `clients` (`clientID`),
  CONSTRAINT `orders_ibfk_2` FOREIGN KEY (`logisticID`) REFERENCES `logistics` (`logisticID`),
  CONSTRAINT `orders_ibfk_3` FOREIGN KEY (`statusID`) REFERENCES `orderstatus` (`orderStatusID`),
  CONSTRAINT `orders_ibfk_4` FOREIGN KEY (`deliveryCityID`) REFERENCES `city` (`cityID`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,1,1,'2025-02-01',4,'Rush order','QC Branch',1),(2,2,2,'2025-02-02',1,'Standard delivery','QC Main',1),(3,3,3,'2025-02-03',2,'For weekend promo','Manila Branch',2),(4,4,4,'2025-02-04',2,'Hotel supplies','Pampanga Hotel',3),(5,5,5,'2025-02-05',3,'Canteen stocks','Laguna Canteen',4),(6,6,6,'2025-02-06',3,'University cafeteria','Bicol University',5),(7,7,7,'2025-02-07',4,'Wholesale order','Cebu Warehouse',7),(8,8,8,'2025-02-08',4,'Distributor allocation','Iloilo Depot',6),(9,9,9,'2025-02-09',3,'Online orders','Tacloban Hub',8),(10,10,10,'2025-02-10',4,'Regular supply','Zamboanga Store',9),(11,1,1,'2025-11-19',1,'1524','steat',2),(12,1,1,'2025-11-19',4,'','steat',1);
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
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
