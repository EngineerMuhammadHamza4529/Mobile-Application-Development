<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['name']))
{
     $catId=$_POST['id'];
     $name=$_POST['name'];
     $desc=$_POST['description'];

    $query="UPDATE category SET category.name = '$name' , category.description = '$desc' WHERE category.id = '$catId'";

    $cmd = mysqli_query($conn,$query);

    if($cmd)
    {
       echo json_encode(["success"=>1,"msg"=>"Category updated."]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Category Not updated!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}
?>