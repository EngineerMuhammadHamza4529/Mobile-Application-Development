<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['id']))
{
     $id=$_POST['id'];  

    $query="SELECT customers.first_name AS customerName,books.title AS BookName, order_items.quantity , books.price AS BookPrice , 
            (order_items.price * order_items.quantity) AS TotalAmount  FROM order_items 
            LEFT JOIN books ON order_items.book_id = books.id
            LEFT JOIN customers ON order_items.customer_id = customers.id
            WHERE order_items.customer_id = '$id' AND order_items.status = 'checkOut'";
    $cmd = mysqli_query($conn,$query);      
    $json_array=array();    
    while($row=mysqli_fetch_assoc($cmd))
    {
     $json_array[]=$row;
    }
   
    $output=json_encode(['Orders_items'=>$json_array]);    
    echo $output;
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>


