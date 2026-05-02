<?php
include("conexion.php");
$usuario = $_POST["username"];
$contrasena = $_POST["password"];
$sql = "SELECT * FROM inicio_sesion 
        WHERE nombre_usuario='$usuario' 
        AND contrasena='$contrasena'";
$resultado = $conn->query($sql);
if ($resultado->num_rows > 0) {
    header("Location: menu.html");
} else {
    echo "Usuario o contraseña incorrectos";
}
?>