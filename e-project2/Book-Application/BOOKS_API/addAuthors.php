<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: GET");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['name']))
{
     $name=$_POST['name'];
     $bio=$_POST['bio'];
     $category=$_POST['category'];
 

    $query="INSERT INTO `authors` (`author_name`, `bio`, `image_url` , `category_id`) VALUES ('$name', '$bio', 'test.jpg', (SELECT category.id FROM category WHERE category.name = '$category'))";

    $cmd = mysqli_query($conn,$query);
      
    if($cmd)
    {
       $last_id = mysqli_insert_id($conn);    
       echo json_encode(["success"=>1,"msg"=>"Author Inserted.","id"=>$last_id]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Author Not Inserted!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>