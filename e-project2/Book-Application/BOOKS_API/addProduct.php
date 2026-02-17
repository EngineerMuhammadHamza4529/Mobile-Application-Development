<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: GET");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['Title']))
{
     $title=$_POST['Title'];
     $price=$_POST['Price'];
     $stockqty=$_POST['StockQuantity'];
     $authors=$_POST['AuthorID'];
     $desc=$_POST['description'];
     $cat=$_POST['CategoryId'];
 

    $query="INSERT INTO `books` (`Title`, `ISBN`, `Price`, `StockQuantity`, `ImageURL`, `AuthorID`, `description`, `CategoryId`) VALUES ('$title', NULL, '$price', '$stockqty', 'test.jpg', (SELECT authors.id from authors WHERE authors.author_name = '$authors'), '$desc', (SELECT category.id FROM category WHERE category.name = '$cat'))";

    $cmd = mysqli_query($conn,$query);
      
    if($cmd)
    {
       $last_id = mysqli_insert_id($conn);    
       echo json_encode(["success"=>1,"msg"=>"Product Inserted.","id"=>$last_id]);
    }
    else
    {
      echo json_encode(["success"=>0,"msg"=>"Product Not Inserted!"]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>