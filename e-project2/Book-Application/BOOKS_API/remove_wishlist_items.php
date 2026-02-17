<?php
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: access");
header("Access-Control-Allow-Methods: POST");
header("Content-Type: application/json; charset=UTF-8");
header("Access-Control-Allow-Headers: Content-Type, Access-Control-Allow-Headers, Authorization, X-Requested-With");

require 'connection.php';

if(isset($_POST['bkId']))
{
     $bkId=$_POST['bkId'];  
     $cusId=$_POST['cusId'];   
     try {
        // Prepare the stored procedure call
        $stmt = $conn->prepare("CALL Remove_Wishlist(?, ?)");
        $stmt->bind_param("ii", $cusId, $bkId);

        if ($stmt->execute()) {
            echo json_encode(['status' => 'success', 'message' => 'Book added to wishlist']);
        } else {
            throw new Exception($stmt->error);
        }
        // remove_wishlist_items.php
        // Close the statement and connection
        $stmt->close();
        $conn->close();
    } catch (Exception $e) {
        echo json_encode(['status' => 'error', 'message' => $e->getMessage()]);
    }
}
else
{
   echo json_encode(["success"=>0,"msg"=>"Please fill all the required fields!"]);
}

?>




