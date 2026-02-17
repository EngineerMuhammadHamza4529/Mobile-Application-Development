<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if (isset($_POST['id'])) {
        $id = $_POST['id'];

        $query = "SELECT category.name, books.BookID , books.Title , books.Price , books.ImageURL AS images , customers.CustomerID , customers.Name , books.description FROM favorite_books 
        LEFT JOIN books ON favorite_books.book_id = books.BookID
        LEFT JOIN customers ON favorite_books.user_id = customers.CustomerID
        LEFT JOIN category ON  books.CategoryId = category.id
        WHERE customers.CustomerID = '$id'";
        $cmd = mysqli_query($conn, $query);
        $json_array = array();
        while ($row = mysqli_fetch_assoc($cmd)) {
                $json_array[] = $row;
        }

        $output = json_encode(['wishlist_items' => $json_array]);
        echo $output;
} else {
        echo json_encode(["success" => 0, "msg" => "Please fill all the required fields!"]);
}

?>