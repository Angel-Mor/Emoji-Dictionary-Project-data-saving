//
//  EmojiTableViewController.swift
//  Emoji Dictionary Project
//
//  Created by Angel Mor on 18/08/25.
//

import UIKit

class EmojiTableViewController: UITableViewController {
    
    var emojis: [Emoji] = []
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        if let savedEmojis = Emoji.loadFromFile() {
            emojis = savedEmojis
        } else {
            emojis = Emoji.sampleEmojis()
        }
        
        self.navigationItem.leftBarButtonItem = self.editButtonItem
    }
    
    
    @IBSegueAction func addEditEmoji(_ coder: NSCoder, sender: Any?) -> AddEditTableViewController? {
        guard let indexpath = sender as? IndexPath else {
            return AddEditTableViewController(coder: coder, emoji: nil)
        }
        return AddEditTableViewController(coder: coder, emoji: emojis[indexpath.row])
    }
    
    // MARK: - Table view data source
    
    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return emojis.count
    }
    
    
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath)
        var content = cell.defaultContentConfiguration()
        
        content.text = "\(emojis[indexPath.row].symbol) - \(emojis[indexPath.row].name)"
        content.secondaryText = emojis[indexPath.row].description
        cell.contentConfiguration = content
        
        cell.showsReorderControl = true
        
        return cell
    }
    
    // Enable delete
    override func tableView(_ tableView: UITableView, commit editingStyle: UITableViewCell.EditingStyle, forRowAt indexPath: IndexPath) {
        if editingStyle == .delete {
            emojis.remove(at: indexPath.row)
            Emoji.saveToFile(emojis: emojis) // save after deletion
            tableView.deleteRows(at: [indexPath], with: .fade)
        }
    }
    
    // Enable rearrange
    override func tableView(_ tableView: UITableView, moveRowAt fromIndexPath: IndexPath, to: IndexPath) {
        let temp = emojis.remove(at: fromIndexPath.row)
        emojis.insert(temp, at: to.row)
        Emoji.saveToFile(emojis: emojis) // save after reorder
    }
    
    override func tableView(_ tableView: UITableView, editingStyleForRowAt indexPath: IndexPath) -> UITableViewCell.EditingStyle {
        return .delete
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        performSegue(withIdentifier: "edit", sender: indexPath)
    }
    
    @IBAction func unwindtoEmojiTVC(segue: UIStoryboardSegue) {
        guard segue.identifier == "saveSegue",
              let addEditTVC = segue.source as? AddEditTableViewController,
              let emoji = addEditTVC.emoji else { return }
        
        if let selectedIndexPath = tableView.indexPathForSelectedRow {
            // Editing existing emoji
            emojis[selectedIndexPath.row] = emoji
            tableView.reloadRows(at: [selectedIndexPath], with: .fade)
        } else {
            // Adding new emoji
            let indexPath = IndexPath(row: emojis.count - 1, section: 0)
            emojis.append(emoji)
            tableView.insertRows(at: [indexPath], with: .fade)
        }
        
        // Save after add/edit
        Emoji.saveToFile(emojis: emojis)
    }
}
