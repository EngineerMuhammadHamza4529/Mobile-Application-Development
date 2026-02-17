<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if (isset($_POST['id'])) {
        $id = $_POST['id'];

        $query = "SELECT order_items.OrderItemID AS orderId ,   customers.CustomerID , books.BookID  ,customers.Name , books.ImageURL, customers.Address , books.Title , books.Price , books.description , order_items.Quantity , (order_items.Quantity * books.Price) AS TotalPrice FROM order_items 
        LEFT JOIN books ON order_items.BookID = books.BookID
        LEFT JOIN customers ON order_items.CustomerID = customers.CustomerID
        WHERE order_items.CustomerID = '$id'";
        $cmd = mysqli_query($conn, $query);
        $json_array = array();
        while ($row = mysqli_fetch_assoc($cmd)) {
                $json_array[] = $row;
        }

        $output = json_encode(['Orders_items' => $json_array]);
        echo $output;
} else {
        echo json_encode(["success" => 0, "msg" => "Please fill all the required fields!"]);
}

?>