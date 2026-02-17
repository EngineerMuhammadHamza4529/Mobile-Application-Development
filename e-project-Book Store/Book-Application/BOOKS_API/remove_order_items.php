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

    $query="DELETE FROM order_items WHERE order_items.OrderItemID = 'id'";

    $cmd = mysqli_query($conn,$query);

    if($cmd)
    {
       echo json_encode(["success"=>1,"msg"=>"Category Deleted."]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Category Not Deleted!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}
?>




