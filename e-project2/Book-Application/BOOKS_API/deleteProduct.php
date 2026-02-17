<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'db_connection.php';

if(isset($_POST['BookID']))
{ 
     $BookID=$_POST['BookID'];
   
    $query="DELETE FROM books WHERE `books.BookID` = '$BookID'";

    $cmd = mysqli_query($conn,$query);

    if($cmd)
    {
       echo json_encode(["success"=>1,"msg"=>"Deleted"]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"UnDeleted"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>