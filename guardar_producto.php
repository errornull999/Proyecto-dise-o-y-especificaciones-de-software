<?php
include("conexion.php");
$producto = $_POST["producto"];
$precio = $_POST["precio"];
$cantidad = $_POST["cantidad"];
$unidad = $_POST["unidad"];
$sql = "INSERT INTO inventario (nombre_producto, precio, cantidad, unidad)
        VALUES ('$producto', '$precio', '$cantidad', '$unidad')";
if ($conn->query($sql) === TRUE) {
    echo "Producto registrado correctamente <br>";
    echo "<a href='menu.html'>Volver al menú</a>";
} else {
    echo "Error: " . $conn->error;
}
?>