<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['name']))
{
     $name=$_POST['name'];
     $description=$_POST['description'];
 

    $query="INSERT INTO `category` (`name`, `description`, `image`) VALUES ('$name' , '$description' , 'test.jpg')";

    $cmd = mysqli_query($conn,$query);
      
    if($cmd)
    {
       $last_id = mysqli_insert_id($conn);    
       echo json_encode(["success"=>1,"msg"=>"Category Inserted.","id"=>$last_id]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Category Not Inserted!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>